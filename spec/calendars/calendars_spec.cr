require "../spec_helper"

describe Office365::Calendars do
  describe "#list_calendars" do
    it "suceeds when everything goes well" do
      SpecHelper.mock_client_auth
      SpecHelper.mock_list_calendars

      client = Office365::Client.new(**SpecHelper.mock_credentials)
      calendar_list = client.list_calendars(mailbox: "foo@bar.com")
      calendar_list.value.size.should eq(1)
      calendar_list.value.first.name.should eq(SpecHelper.mock_calendar.name)
    end
  end

  describe "#list_calendar_groups" do
    it "suceeds when everything goes well" do
      SpecHelper.mock_client_auth
      SpecHelper.mock_list_calendar_groups

      client = Office365::Client.new(**SpecHelper.mock_credentials)
      list = client.list_calendar_groups(mailbox: "foo@bar.com")
      list.is_a?(Office365::CalendarGroupQuery)
      list.value.size.should eq(1)
    end
  end

  describe "#create_calendar" do
    it "suceeds when everything goes well" do
      SpecHelper.mock_client_auth
      SpecHelper.mock_create_calendar

      client = Office365::Client.new(**SpecHelper.mock_credentials)
      calendar = client.create_calendar(mailbox: "foo@bar.com", name: "I Love Calendars")
      calendar.is_a?(Office365::Calendar)
    end
  end

  describe "#create_calendar_group" do
    it "suceeds when everything goes well" do
      SpecHelper.mock_client_auth
      SpecHelper.mock_create_calendar_group

      client = Office365::Client.new(**SpecHelper.mock_credentials)
      calendar = client.create_calendar_group(mailbox: "foo@bar.com", name: "I Love Calendar Groups")
      calendar.should be_a(Office365::CalendarGroup)
    end
  end

  describe "#delete_calendar" do
    it "suceeds when everything goes well" do
      SpecHelper.mock_client_auth
      SpecHelper.mock_delete_calendar

      client = Office365::Client.new(**SpecHelper.mock_credentials)
      client.delete_calendar(mailbox: "foo@bar.com", id: "1234").should eq(true)
    end
  end

  describe "#delete_calendar_group" do
    it "suceeds when everything goes well" do
      SpecHelper.mock_client_auth
      SpecHelper.mock_delete_calendar_group

      client = Office365::Client.new(**SpecHelper.mock_credentials)
      client.delete_calendar_group(mailbox: "foo@bar.com", id: "1234").should eq(true)
    end
  end

  describe "#get_availability" do
    it "suceeds when everything goes well" do
      SpecHelper.mock_client_auth
      SpecHelper.mock_get_availability

      client = Office365::Client.new(**SpecHelper.mock_credentials)
      availability = client.get_availability(mailbox: "foo@bar.com",
        mailboxes: ["foo@bar.com", "foo@baz.com"],
        starts_at: Time.local,
        ends_at: Time.local + 1.hour)

      typeof(availability).should eq(Array(Office365::AvailabilitySchedule))
      availability.first.calendar.should eq("foo@bar.com")
    end

    it "uses /me when the mailbox is nil" do
      WebMock.stub(:post, "https://graph.microsoft.com/v1.0/me/calendar/getSchedule")
        .to_return(SpecHelper.mock_availability.to_json)

      client = Office365::Client.new("a_token")
      starts_at = Time.utc(2020, 1, 1, 10)
      ends_at = starts_at + 1.hour

      client.get_availability_request(nil, ["foo@bar.com"], starts_at, ends_at).path
        .should eq("/v1.0/me/calendar/getSchedule")
      client.get_availability_request("foo@bar.com", ["foo@bar.com"], starts_at, ends_at).path
        .should eq("/v1.0/users/foo%40bar.com/calendar/getSchedule")

      availability = client.get_availability(mailbox: nil, mailboxes: ["foo@bar.com"], starts_at: starts_at, ends_at: ends_at)
      availability.first.calendar.should eq("foo@bar.com")
    end
  end

  describe "#list_calendar_permissions" do
    it "succeeds when user has delegated access" do
      SpecHelper.mock_client_auth
      SpecHelper.mock_list_calendar_permissions("foo@bar.com")

      client = Office365::Client.new(**SpecHelper.mock_credentials)
      permissions = client.list_calendar_permissions(mailbox: "foo@bar.com")

      permissions.value.size.should eq(2)

      delegate = permissions.value.first
      delegate.role.should eq("delegateWithoutPrivateEventAccess")
      delegate.email_address.address.should eq("delegate@bar.com")
      delegate.is_removable.should be_true
      delegate.is_inside_organization.should be_true
    end

    it "returns only organization when user has no access" do
      SpecHelper.mock_client_auth
      SpecHelper.mock_list_calendar_permissions_no_access("john@bar.com")

      client = Office365::Client.new(**SpecHelper.mock_credentials)
      permissions = client.list_calendar_permissions(mailbox: "john@bar.com")

      permissions.value.size.should eq(1)
      permissions.value.first.email_address.name.should eq("My Organization")
      permissions.value.first.role.should eq("freeBusyRead")
    end
  end
end
