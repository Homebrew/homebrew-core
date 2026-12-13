class NetworkDoctor < Formula
  desc "Network troubleshooting TUI"
  homepage "https://github.com/heymaikol/network-doctor/"
  url "https://github.com/heymaikol/network-doctor/archive/refs/tags/v2.5.1.tar.gz"
  sha256 "e00bc7bd973fdffb3866fa32d7b74662edee1982d9988d70c9e4817477764001"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "fa9b9959108b7e8ca355bb5f9c7ee14c1a745bea2a910e413f8d2ead2ac709aa"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f843974176505eb11a1d040ed4846f3fe2ec671a75b87e19d0ee15a3fec31264"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f843974176505eb11a1d040ed4846f3fe2ec671a75b87e19d0ee15a3fec31264"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f843974176505eb11a1d040ed4846f3fe2ec671a75b87e19d0ee15a3fec31264"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f619ce2ed0e18bca261d5a0ab6c12001a7ee47ea69fb813c8835d51cfbe20af0"
    sha256 cellar: :any,                 x86_64_linux:      "42ad2a01238abce474a64b8217efa981f60d227e1fb8959df9a35fa63173e69b"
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
