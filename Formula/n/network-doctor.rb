class NetworkDoctor < Formula
  desc "Network troubleshooting TUI"
  homepage "https://github.com/heymaikol/network-doctor/"
  url "https://github.com/heymaikol/network-doctor/archive/refs/tags/v2.6.0.tar.gz"
  sha256 "88846e8dd12e48c90009997b5a65168683d6ae63da73ae9da1b1f0ab4c1e5566"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "90631225afa02ba802ff48c69446ce6380a8742062b732788d1dd1eeeaf80663"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b13864ad4ab0657859bdf3f4ad5b3384002e8deb8cd69a37b2c3f2889a0ba46b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b13864ad4ab0657859bdf3f4ad5b3384002e8deb8cd69a37b2c3f2889a0ba46b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b13864ad4ab0657859bdf3f4ad5b3384002e8deb8cd69a37b2c3f2889a0ba46b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "23238dce44bd84659a2394a51fa9e9deb645791417e4d1f78612496b1115baf2"
    sha256 cellar: :any,                 x86_64_linux:      "15e07ca6956c3f4c4e9996e731b86a63a19da28e57abb12e08dd0bfb86d3d420"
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
