class Ada < Formula
  desc "Headless coding agent for editors, shells and CI"
  homepage "https://ada.agi.li/"
  url "https://github.com/miantiao-me/ada/archive/refs/tags/v2.3.0.tar.gz"
  sha256 "60c3a8a3497915603595a52a1bb9624baa1baf64bd8b50fbabac964700fdc2f8"
  license "MIT"
  head "https://github.com/miantiao-me/ada.git", branch: "main"

  bottle do
    manifest_sha256 "637c872404cae1f24b92126ca82f28c769f6ffd72b1b86b9c6dba77084462823"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "07e39bebb084c3a072e07b68c0be2268d7a01b03cc7c1fc8dd34dd18b0f0b25e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "de61c5fddc308bc418691e1ebc84da8523cfa5dfb6648b6493900fe797d992d1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7bf3cc4acb9cdee9758f4ee25edbd83e06e93febd1b2574f715aa1fa4b0aeb0f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6d140904f413f12417c5087e28c83c93013dc6b93c67d2bc0c3e5b5512bcf5a8"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "7c538cdd81d047a02166b46c0cec49b53d3bbe2114bc620bc6c056836ad194dd"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "make", "build", "VERSION=#{version}", "OUTPUT=#{bin}/ada"
  end

  test do
    ENV["ADA_OFFLINE"] = "1"
    request = <<~JSON
      {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":2}}
    JSON
    result = JSON.parse(pipe_output("#{bin}/ada acp", request, 0)).fetch("result")
    assert_equal 2, result.fetch("protocolVersion")
    assert_equal version.to_s, result.dig("info", "version")
  end
end
