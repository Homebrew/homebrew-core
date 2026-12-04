class Sofka < Formula
  desc "Kubernetes TUI, reimagined in Rust"
  homepage "https://github.com/nklmilojevic/sofka"
  url "https://github.com/nklmilojevic/sofka/archive/refs/tags/v0.42.0.tar.gz"
  sha256 "8d7ab12f5f1307d7c6deabc7abf97a9f9dc2d93b838bc6fb954dec771a1342c2"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "d3ad8c10d1e4ad13fe6102a68049cc424b1213937f6c387a61a05987ef943641"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "15e32dc931acc155a8a96a7d2b8dcd33e4f751de0aae6f03229b79e068859cea"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b5efb3ed0349ea33d59652b48806609533153af56e6b7e9d890dc06adacf98e2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "85b7f8f19c77d126f9db0554b7c13891de3064892fa2eb2aa0100a513ecc0060"
    sha256 cellar: :any,                 arm64_linux:       "69191112e9ad4b60d8ec948e203718837e25bed17183147b8e070ecb2d86e007"
    sha256 cellar: :any,                 x86_64_linux:      "70ca1a3adae906b8d88aed4614db278534297a8ceddcd366c25bc216d48951f1"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"sofka", "completion")
  end

  test do
    assert_equal "sofka #{version}\n", shell_output("#{bin}/sofka --version")
    assert_match "failed to read kubeconfig", shell_output("#{bin}/sofka --check 2>&1", 1)
  end
end
