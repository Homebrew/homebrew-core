class Ada < Formula
  desc "Headless coding agent for editors, shells and CI"
  homepage "https://ada.agi.li/"
  url "https://github.com/miantiao-me/ada/archive/refs/tags/v2.3.2.tar.gz"
  sha256 "1bfd9caf7461005605653d5e419380d08d10d6e0f4011cc6de8f54e141868825"
  license "MIT"
  head "https://github.com/miantiao-me/ada.git", branch: "main"

  bottle do
    manifest_sha256 "264769f9b5c869e6f17c168acd91cf7d0320e0b490cda4f84187fbecf3a6c2de"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2ca407e7565610a1d505fe0bcfdb631ae1b1de72117584f04ac023bd9933ed40"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "50827a21a7a33e918c531e81e5d0a32239fba29ca012d4ff71ca07ed2bb99ae6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "432e7006cac40b09c7abd25f71a000b680d8e392b75a44b9ae3841be75881b2e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "54f34872d7eb5979e487a759a5684b95e58b87153e014801b17f898eda36ad7b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "8387ff505c14804ded9eead0605947f04f8923916d5616e71df68c642c0549c8"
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
