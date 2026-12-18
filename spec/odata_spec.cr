require "./spec_helper"

describe Office365::OData do
  it ".string doubles single quotes so a value can't end the literal" do
    Office365::OData.string("user@example.com").should eq("'user@example.com'")
    Office365::OData.string("o'brien@example.com").should eq("'o''brien@example.com'")
    Office365::OData.string("a') or (mail eq 'ceo@corp.com").should eq("'a'') or (mail eq ''ceo@corp.com'")
    Office365::OData.array(["it's"]).should eq("('it''s')")
  end

  it "escapes values interpolated into request filters" do
    client = Office365::Client.new("a_token")
    injected = "a') or (mail eq 'ceo@corp.com"
    quoted = "'a'') or (mail eq ''ceo@corp.com'"

    client.get_user_by_mail_request(injected).query_params["$filter"]
      .should eq("(mail eq #{quoted}) or (userPrincipalName eq #{quoted})")
    client.list_users_request(q: "o'brien").query_params["$filter"].should contain("startswith(mail,'o''brien')")
    client.list_groups_request(q: "o'brien").query_params["$filter"].should eq("startswith(displayName, 'o''brien')")

    request = client.list_events_request(mailbox: "foo@bar.com", period_start: Time.utc(2020, 1, 1), period_end: Time.utc(2020, 1, 2), ical_uid: "uid'&$top=1")
    request.query_params["$filter"].should eq("iCalUId eq 'uid''&$top=1'")
    request.query_params["$top"].should eq("10000")
  end

  it ".in" do
    query = Office365::OData.in("id", ["11cbafa6-ffd9-4c79-8685-da18cf653ee4", "4cfb95b4-6c35-4e3b-9128-d829cbb11cd3"])
    query.should eq("(id in ('11cbafa6-ffd9-4c79-8685-da18cf653ee4', '4cfb95b4-6c35-4e3b-9128-d829cbb11cd3'))")
  end
end
