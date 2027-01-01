class NetworkDoctor < Formula
  desc "Network troubleshooting TUI"
  homepage "https://github.com/heymaikol/network-doctor/"
  url "https://github.com/heymaikol/network-doctor/archive/refs/tags/v2.6.1.tar.gz"
  sha256 "e2fb81970593b0fa27fa07cfeaa69f27267e638abe6cb5dba9fd6eccde5ecb47"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "a46043d32b70c3062f57273ac786e580fc84d14d9d7194da346a50b529b150a1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5ce87ae8e5794fa8dea5d198226fa0d19c9a15c1c70ce299afbf340af3f5af49"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5ce87ae8e5794fa8dea5d198226fa0d19c9a15c1c70ce299afbf340af3f5af49"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5ce87ae8e5794fa8dea5d198226fa0d19c9a15c1c70ce299afbf340af3f5af49"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ed7b6863114dbb95b2886ba2f8227113bbab1d9cfeb83afed5a9610595bc720e"
    sha256 cellar: :any,                 x86_64_linux:      "10cc7b64eeb7a2ee5a76ecfeaa49385bbbc9ac2a76f3a06e42a0b6ff8f3ad773"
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
