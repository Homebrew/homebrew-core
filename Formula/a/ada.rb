class Ada < Formula
  desc "Headless coding agent for editors, shells and CI"
  homepage "https://ada.agi.li/"
  url "https://github.com/miantiao-me/ada/archive/refs/tags/v2.3.2.tar.gz"
  sha256 "1bfd9caf7461005605653d5e419380d08d10d6e0f4011cc6de8f54e141868825"
  license "MIT"
  head "https://github.com/miantiao-me/ada.git", branch: "main"

  bottle do
    manifest_sha256 "b9bd4a1146283c65ea640b8d0da325030ca1dfdac3e5a72e49a8b6607cfd2e36"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "27e77b940e83f8ed080eb721cd4472aa0fa0fad1317e5b965b2ee68626ff2256"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6c7cbdd761acfcf0ee70b034c71fad82863187a9fc2ed5b3eb89f164b6cbcd2d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1007af594f6e13caaefa0d62e2c9798bbe1143697f9830882ae46dc307ec553c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c4d255e8f699a3a404c9dce762aef7d9907469eb9b4fadc2d2b4bc0ffbdfa4ec"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "ff3b1f6ffb9e02052e3392091ba95e37cc17a62f0613d3b67c1279652df022cb"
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
