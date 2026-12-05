class NetworkDoctor < Formula
  desc "Network troubleshooting TUI"
  homepage "https://github.com/heymaikol/network-doctor/"
  url "https://github.com/heymaikol/network-doctor/archive/refs/tags/v2.4.2.tar.gz"
  sha256 "0e886a899e4a21a2636e508b74aabd643b4855ac423c609e111f5265cb6c2c00"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "050aaab956f3254931abefcd86816d014501c0e3aa06b9c2833a14443069bfb3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6bb961ab6d3545124eb8e1e0545571125e7d51857ec5ca6e64ccb391de16db1c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6bb961ab6d3545124eb8e1e0545571125e7d51857ec5ca6e64ccb391de16db1c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6bb961ab6d3545124eb8e1e0545571125e7d51857ec5ca6e64ccb391de16db1c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fc6eda34a048e95beefb9528924954da34e7a209cf5191eb3c504e0890cf2ff5"
    sha256 cellar: :any,                 x86_64_linux:      "7f2e3817c245a4e7282f20988dad1a2b25049bd4f3b48969e7b3a57cfa0e83da"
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
