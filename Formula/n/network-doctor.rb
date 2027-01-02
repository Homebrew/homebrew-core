class NetworkDoctor < Formula
  desc "Network troubleshooting TUI"
  homepage "https://github.com/heymaikol/network-doctor/"
  url "https://github.com/heymaikol/network-doctor/archive/refs/tags/v2.7.0.tar.gz"
  sha256 "cef45068c3fdc520c74494f5ae07e25217a70fcd28673d650caf9223886eeeec"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "77ce7684d0a3609456deee89e1cc7251cc00894bf027c49b6469ce179847fe24"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cc60eabc5058c5bbb1bfadf66a189a40e4a85741a2e2f742dac3172a824ad723"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cc60eabc5058c5bbb1bfadf66a189a40e4a85741a2e2f742dac3172a824ad723"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cc60eabc5058c5bbb1bfadf66a189a40e4a85741a2e2f742dac3172a824ad723"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fb09c4f9a2e91ff76c73a91f38d2e50f4e186ff674a459e9fd9f30541e22f98c"
    sha256 cellar: :any,                 x86_64_linux:      "8be151d4d7f325cd0f1d2e990ea2400b6672c0bed22771b5117c2eeb479388d0"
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
