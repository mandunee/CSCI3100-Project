require 'rails_helper'

RSpec.describe "messages/create.html.erb", type: :view do
  it 'renders the create placeholder template content' do
    render

    expect(rendered).to include('Messages#create')
    expect(rendered).to include('Find me in app/views/messages/create.html.erb')
  end
end
