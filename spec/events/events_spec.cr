require "../spec_helper"

describe Office365::Events do
  describe "#list_events" do
    it "suceeds when everything goes well" do
      SpecHelper.mock_client_auth
      SpecHelper.mock_list_events

      client = Office365::Client.new(**SpecHelper.mock_credentials)
      list = client.list_events(mailbox: "foo@bar.com", period_start: Time.utc(2020, 1, 1, 0, 0), period_end: Time.utc(2020, 6, 1, 0, 0))
      list.value.size.should eq(1)
      list.value.first.subject.should eq(SpecHelper.mock_event.subject)
    end
    it "succeeds when everything goes well when we batch requests" do
      SpecHelper.mock_client_auth
      SpecHelper.mock_list_events
      SpecHelper.mock_batch_list_events

      client = Office365::Client.new(**SpecHelper.mock_credentials)
      request_1 = client.list_events_request(mailbox: "foo@bar.com", period_start: Time.utc(2020, 1, 1, 0, 0), period_end: Time.utc(2020, 6, 1, 0, 0))
      request_2 = client.get_event_request(id: "1234", mailbox: "foo@bar.com")
      results = client.batch({request_1, request_2})
      list = client.list_events(results[request_1])
      list.value.size.should eq(1)
      list.value.first.subject.should eq(SpecHelper.mock_event.subject)
      event = client.get_event(results[request_2])
      event.subject.should eq(SpecHelper.mock_event.subject)
      event.response_status.not_nil!.response.should eq(SpecHelper.mock_event.response_status.not_nil!.response)
    end

    it "raises an error when query is incorrectly formatted" do
      expect_raises(JSON::Error) do
        SpecHelper.mock_client_auth
        SpecHelper.mock_list_events_error

        client = Office365::Client.new(**SpecHelper.mock_credentials)
        client.list_events(mailbox: "bar@foo.com", period_start: Time.utc(2020, 1, 1, 0, 0), period_end: Time.utc(2020, 6, 1, 0, 0))
      end
    end
  end

  describe "#create_event UTC" do
    it "suceeds when everything goes well" do
      SpecHelper.mock_client_auth
      SpecHelper.mock_create_event

      client = Office365::Client.new(**SpecHelper.mock_credentials)
      event = client.create_event(**SpecHelper.mock_event_data.merge({mailbox: "foo@bar.com"}))
      event.subject.should eq(SpecHelper.mock_event.subject)
    end
  end

  describe "#create_event with tz" do
    it "suceeds when everything goes well" do
      SpecHelper.mock_client_auth
      SpecHelper.mock_create_event_tz

      client = Office365::Client.new(**SpecHelper.mock_credentials)
      event = client.create_event(**SpecHelper.mock_event_data.merge({mailbox: "foo@bar.com"}))
      event.timezone.should eq(SpecHelper.mock_tz)
      event.starts_at.not_nil!.location.to_s.should eq(SpecHelper.mock_tz)
      event.ends_at.not_nil!.location.to_s.should eq(SpecHelper.mock_tz)
    end
  end

  describe "#get_event UTC" do
    it "suceeds when everything goes well" do
      SpecHelper.mock_client_auth
      SpecHelper.mock_get_event

      client = Office365::Client.new(**SpecHelper.mock_credentials)
      event = client.get_event(id: "1234", mailbox: "foo@bar.com")
      event.subject.should eq(SpecHelper.mock_event.subject)
      event.response_status.not_nil!.response.should eq(SpecHelper.mock_event.response_status.not_nil!.response)
    end
  end

  describe "#get_event with tz" do
    it "suceeds when everything goes well" do
      SpecHelper.mock_client_auth
      SpecHelper.mock_get_event_tz

      client = Office365::Client.new(**SpecHelper.mock_credentials)
      event = client.get_event(id: "1234", mailbox: "foo@bar.com")
      event.timezone.should eq(SpecHelper.mock_tz)
      event.starts_at.not_nil!.location.to_s.should eq(SpecHelper.mock_tz)
      event.ends_at.not_nil!.location.to_s.should eq(SpecHelper.mock_tz)
    end
  end

  describe "#update_event UTC" do
    it "suceeds when everything goes well" do
      SpecHelper.mock_client_auth
      SpecHelper.mock_update_event

      client = Office365::Client.new(**SpecHelper.mock_credentials)
      event = SpecHelper.mock_event
      event.subject = "A Whole New Name!"
      updated_event = client.update_event(event: event, mailbox: "foo@bar.com")
      event.subject.should eq(updated_event.subject)
    end
  end

  describe "#update_event_request" do
    it "sends the full event body by default (notifies all attendees)" do
      client = Office365::Client.new("a_token")
      event = SpecHelper.mock_event
      event.id = "1234"
      event.subject = "A Whole New Name!"

      request = client.update_event_request(event: event, mailbox: "foo@bar.com")
      body = JSON.parse(request.body.not_nil!).as_h

      body["subject"].should eq("A Whole New Name!")
      body.has_key?("attendees").should be_true
    end

    it "sends only the attendees property when notify_existing_attendees is false" do
      client = Office365::Client.new("a_token")
      event = SpecHelper.mock_event
      event.id = "1234"
      event.subject = "A Whole New Name!"

      request = client.update_event_request(event: event, mailbox: "foo@bar.com", notify_existing_attendees: false)
      body = JSON.parse(request.body.not_nil!).as_h

      # Only the attendees property should be present so Graph notifies the
      # changed (newly added) attendees only.
      body.keys.should eq(["attendees"])
      body["attendees"].as_a.size.should eq(event.attendees.size)
    end
  end

  describe "#update_event with tz" do
    it "suceeds when everything goes well" do
      SpecHelper.mock_client_auth
      SpecHelper.mock_update_event_tz

      client = Office365::Client.new(**SpecHelper.mock_credentials)
      event = SpecHelper.mock_event_tz
      event.subject = "A Whole New Name!"
      updated_event = client.update_event(event: event, mailbox: "foo@bar.com")
      updated_event.timezone.should eq(SpecHelper.mock_tz)
      updated_event.starts_at.not_nil!.location.to_s.should eq(SpecHelper.mock_tz)
      updated_event.ends_at.not_nil!.location.to_s.should eq(SpecHelper.mock_tz)
    end
  end

  describe "#delete_event" do
    it "suceeds when everything goes well" do
      SpecHelper.mock_client_auth
      SpecHelper.mock_delete_event

      client = Office365::Client.new(**SpecHelper.mock_credentials)
      client.delete_event(id: "1234", mailbox: "foo@bar.com").should eq(true)
    end
  end

  describe "#decline_event" do
    it "suceeds when everything goes well" do
      SpecHelper.mock_client_auth
      SpecHelper.mock_decline_event

      client = Office365::Client.new(**SpecHelper.mock_credentials)
      client.decline_event(id: "1234", mailbox: "foo@bar.com").should eq(true)
    end
  end

  describe "#accept_event" do
    it "suceeds when everything goes well" do
      SpecHelper.mock_client_auth
      SpecHelper.mock_accept_event

      client = Office365::Client.new(**SpecHelper.mock_credentials)
      client.accept_event(id: "1234", mailbox: "foo@bar.com").should eq(true)
    end
  end

  describe "current user (/me) requests" do
    it "uses /me when the mailbox is nil" do
      client = Office365::Client.new("a_token")
      period_start = Time.utc(2020, 1, 1, 0, 0)
      period_end = Time.utc(2020, 6, 1, 0, 0)
      event = SpecHelper.mock_event
      event.id = "1234"

      client.list_events_request(mailbox: nil, period_start: period_start, period_end: period_end).resource
        .should start_with("/v1.0/me/calendar/calendarView?")
      client.create_event_request(**SpecHelper.mock_event_data.merge({mailbox: nil})).path
        .should eq("/v1.0/me/calendar/events")
      client.get_event_request(id: "1234", mailbox: nil).path
        .should eq("/v1.0/me/calendar/events/1234")
      client.update_event_request(event: event, mailbox: nil).path
        .should eq("/v1.0/me/calendar/events/1234")
      client.delete_event_request(id: "1234", mailbox: nil).path
        .should eq("/v1.0/me/calendar/events/1234")
      client.decline_event_request(id: "1234", mailbox: nil).path
        .should eq("/v1.0/me/calendar/events/1234/decline")
      client.cancel_event_request(id: "1234", mailbox: nil).path
        .should eq("/v1.0/me/calendar/events/1234/cancel")
      client.accept_event_request(id: "1234", mailbox: nil).path
        .should eq("/v1.0/me/calendar/events/1234/accept")
    end

    it "uses /me calendars when the mailbox is nil and a calendar id is given" do
      client = Office365::Client.new("a_token")
      period_start = Time.utc(2020, 1, 1, 0, 0)
      period_end = Time.utc(2020, 6, 1, 0, 0)
      event = SpecHelper.mock_event
      event.id = "1234"

      client.list_events_request(mailbox: nil, calendar_id: "cal-123", period_start: period_start, period_end: period_end).resource
        .should start_with("/v1.0/me/calendars/cal-123/calendarView?")
      client.create_event_request(**SpecHelper.mock_event_data.merge({mailbox: nil, calendar_id: "cal-123"})).path
        .should eq("/v1.0/me/calendars/cal-123/events")
      client.get_event_request(id: "1234", mailbox: nil, calendar_id: "cal-123").path
        .should eq("/v1.0/me/calendars/cal-123/events/1234")
      client.update_event_request(event: event, mailbox: nil, calendar_id: "cal-123").path
        .should eq("/v1.0/me/calendars/cal-123/events/1234")
      client.delete_event_request(id: "1234", mailbox: nil, calendar_id: "cal-123").path
        .should eq("/v1.0/me/calendars/cal-123/events/1234")
      client.decline_event_request(id: "1234", mailbox: nil, calendar_id: "cal-123").path
        .should eq("/v1.0/me/calendars/cal-123/events/1234/decline")
      client.cancel_event_request(id: "1234", mailbox: nil, calendar_id: "cal-123").path
        .should eq("/v1.0/me/calendars/cal-123/events/1234/cancel")
      client.accept_event_request(id: "1234", mailbox: nil, calendar_id: "cal-123").path
        .should eq("/v1.0/me/calendars/cal-123/events/1234/accept")
    end

    it "still uses /users when a calendar email overrides a nil mailbox" do
      client = Office365::Client.new("a_token")
      period_start = Time.utc(2020, 1, 1, 0, 0)
      period_end = Time.utc(2020, 6, 1, 0, 0)

      path = client.list_events_request(mailbox: nil, calendar_id: "room@example.com", period_start: period_start, period_end: period_end).resource
      path.should start_with("/v1.0/users/room%40example.com/calendar/calendarView?")
    end
  end
end
