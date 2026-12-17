class Terrahour < Formula
  include Language::Python::Virtualenv

  desc "World clock for the terminal with a day and night map and a 24-hour timeline"
  homepage "https://acoci86.github.io/terrahour/"
  url "https://files.pythonhosted.org/packages/cf/21/ba43d24f5259d801942056be673e3a865e4744db70a4c6d94a9c0c869e6d/terrahour-1.0.9.tar.gz"
  sha256 "d3f3c6644ac5f2221b114852a657049af185cd906741131d9cea9317d64b33dd"
  license "MIT"
  head "https://github.com/ACoci86/terrahour.git", branch: "main"

  bottle do
    manifest_sha256 "4c6e162baf26a8231400dec7a8a478c85a37b34ebfb3da535f416180108cbb99"
    sha256 cellar: :any_skip_relocation, all: "09411bcfb964c33ef384addabb584dcb26238ca557e37273157dc9bc9067f7cf"
  end

  depends_on "python@3.15"

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
  end

  test do
    assert_match "terrahour #{version}", shell_output("#{bin}/terrahour --version")

    output = shell_output("#{bin}/terrahour --line --at 2026-06-21T12:00Z Tokyo=Asia/Tokyo NYC=America/New_York")
    assert_equal "TOK 21:00 · NYC 08:00", output.strip

    json = JSON.parse(shell_output("#{bin}/terrahour --json --at 2026-06-21T12:00Z Asia/Tokyo"))
    assert_equal 540, json["cities"].first["utc_offset_minutes"]
  end
end
