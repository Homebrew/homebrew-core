class Ada < Formula
  desc "Headless coding agent for editors, shells and CI"
  homepage "https://ada.agi.li/"
  url "https://github.com/miantiao-me/ada/archive/refs/tags/v2.3.3.tar.gz"
  sha256 "4057c2ae3c8d3492af05addcf0c3a3396e9ef5805ff1fc28c5ca6f16d8acfd19"
  license "MIT"
  head "https://github.com/miantiao-me/ada.git", branch: "main"

  bottle do
    manifest_sha256 "bf562ad600195324c9799e328d88467402e719f3bada6b4520216a92026dcec3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "284609f375c8dd60c1b9f3c257468ca39c4837ceb582b8b98cebac6194d71f93"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7b0bbb4dc5716de3c6fceddee6858b94f353a1d011fee0569db249466a0b41a3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "855d7f1274781726dc7b07f2d7dd14e1f4153a1f3b9bbac1e91bbd59752bd76b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "db476d7946b2f3ea229ef55d284d733171574eb318314bb627d65e3567fe4ccd"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "1a75ff704fd8434d08b5a826ad28ee37e3e6d4c413d24f5edeecdc7ee20458f9"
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
