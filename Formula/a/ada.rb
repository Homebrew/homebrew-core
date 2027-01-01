class Ada < Formula
  desc "Headless agent for terminals, editors and CI"
  homepage "https://ada.agi.li/"
  url "https://github.com/miantiao-me/ada/archive/refs/tags/v2.3.5.tar.gz"
  sha256 "2400b2fed7e32bd7f698ee7932a6a9946a7e4e9655fe24dffd302ae5012ba7f8"
  license "MIT"
  head "https://github.com/miantiao-me/ada.git", branch: "main"

  bottle do
    manifest_sha256 "c3a111741919b42c64e3f3b287625d2f0bd0f9ec984dc9f87905dab3f42ba2c7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ed66c82e9d1403c86f88cb5cf858f5d42cecc06834731a3752f93dbaa4852887"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9512892a9ee9536d11bc54f93a814f4e7d11afe9488c14eabab66280428a5862"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d87c121845f2251e9c7a9d0ddaf6feb5a639b40550f457a163e9d490903497e6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d9440059c51c77aa5468ef0eb70d183360dd499c1630e72271adb707714ed53d"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "4831d0baf15ba78f63dd57b7cab8efcc424728933eae6fa7f1d8362a03f05e60"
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
