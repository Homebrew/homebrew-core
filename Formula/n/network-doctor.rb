class NetworkDoctor < Formula
  desc "Network troubleshooting TUI"
  homepage "https://github.com/heymaikol/network-doctor/"
  url "https://github.com/heymaikol/network-doctor/archive/refs/tags/v2.5.2.tar.gz"
  sha256 "4f5526dffaddb12ad67de0699e15b0f35f74444ac7c9eab7c34847ed8a32cc4b"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "c70a07c55879bd4068cbaba9762e20da8cfd24f230edf337a4fb698b47f80a3e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "22f5df1df5c174c56d271133b1243dea4494d9317a5f124d2d56694569b4fc32"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "22f5df1df5c174c56d271133b1243dea4494d9317a5f124d2d56694569b4fc32"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "22f5df1df5c174c56d271133b1243dea4494d9317a5f124d2d56694569b4fc32"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e797fb8dc17e0815e0597751cadc1745a53201b7377aeb567905fbd2498acabe"
    sha256 cellar: :any,                 x86_64_linux:      "fdd1effc6716af0fd7aab63eee8e9349f863a9a277634c7d31e3bf9b307115c2"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}", output: bin/"netdoc")
  end

  test do
    output = JSON.parse shell_output("#{bin}/netdoc -json")
    assert_equal version.to_s, output["version"]
    assert_equal true, output["checks"].any? { |hash| hash["id"] == "iface" && hash["status"] == "PASS" }
  end
end
