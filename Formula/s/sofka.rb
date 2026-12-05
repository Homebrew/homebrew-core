class Sofka < Formula
  desc "Kubernetes TUI, reimagined in Rust"
  homepage "https://github.com/nklmilojevic/sofka"
  url "https://github.com/nklmilojevic/sofka/archive/refs/tags/v0.42.0.tar.gz"
  sha256 "8d7ab12f5f1307d7c6deabc7abf97a9f9dc2d93b838bc6fb954dec771a1342c2"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "8692ae65d41b4476b466934e6021548240d446a8a79d59946948e1ccbdbad166"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "401991026fde262d52f17a9ced931ac9bd57bca33fc650eb94a976a422b68f56"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "25a07f4cf1bd713187c350da1b71ef21a604e5849b183d02c5130a557597e656"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b9bb2bfa3c901431ee9c7de68ad9e897eedc5a5bf4aa0300e470805a607c255c"
    sha256 cellar: :any,                 arm64_linux:       "ade0370aaf97248e242ec34924097cd27efb51434df265d2edc46e777570c8e5"
    sha256 cellar: :any,                 x86_64_linux:      "71c145cc404e267ba05dd0006cb8ffa49a177dd0b1e1a918992bf00a86251f73"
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
