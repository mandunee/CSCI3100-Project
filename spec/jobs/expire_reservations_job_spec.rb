require "rails_helper"

RSpec.describe ExpireReservationsJob, type: :job do
  let!(:college) { College.create!(name: "Job Test College") }
  let!(:seller) do
    User.create!(
      email: "job_seller@test.com",
      password: "password",
      first_name: "Job",
      last_name: "Seller",
      college: college
    )
  end

  it "expires old reservations and restores reserved status to available" do
    item = Item.create!(
      title: "Reserved Item",
      description: "Old reservation",
      price: 10,
      state: "Good",
      status: "Reserved",
      reserved_at: 25.hours.ago,
      user: seller,
      college: college
    )

    described_class.perform_now

    item.reload
    expect(item.reserved_at).to be_nil
    expect(item.status).to eq("Available")
    expect(item.state).to eq("Good")
  end

  it "clears stale reservation timestamp without overriding condition-style states" do
    item = Item.create!(
      title: "Condition Item",
      description: "Still using condition labels",
      price: 20,
      state: "Like New",
      reserved_at: 25.hours.ago,
      user: seller,
      college: college
    )

    described_class.perform_now

    item.reload
    expect(item.reserved_at).to be_nil
    expect(item.state).to eq("Like New")
  end
end
