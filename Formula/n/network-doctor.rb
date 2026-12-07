class NetworkDoctor < Formula
  desc "Network troubleshooting TUI"
  homepage "https://github.com/heymaikol/network-doctor/"
  url "https://github.com/heymaikol/network-doctor/archive/refs/tags/v2.4.3.tar.gz"
  sha256 "08b1a1f0d469571b1c66c3677749e6e57f6e5646262edc73aa0500e3532bb0ba"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "c85a4d4746e261ca78ed17d57a5b59b19a859ceb8b4087dec63281fa6afe5c65"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cfc1b83c546213c40f4633cae98af394054d36c563497429747c6e9028af3609"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cfc1b83c546213c40f4633cae98af394054d36c563497429747c6e9028af3609"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cfc1b83c546213c40f4633cae98af394054d36c563497429747c6e9028af3609"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "758ca5d2d98a6c84e3859b174c7145c339a91d886c343f731b206f876152a97d"
    sha256 cellar: :any,                 x86_64_linux:      "e204d691348eb2bbd86b00af805edaec734852f624bdfd19fa6f1c87bb23be96"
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
