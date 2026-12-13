class Sofka < Formula
  desc "Kubernetes TUI, reimagined in Rust"
  homepage "https://github.com/nklmilojevic/sofka"
  url "https://github.com/nklmilojevic/sofka/archive/refs/tags/v0.44.1.tar.gz"
  sha256 "a7b642cb3f0220d18beee002346216e1115c0459549f3856b28698b0f034b979"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "3c8060bc98bab59e97a889ca3d6ce23740eaf61fc9de0bf113a613be9b39e721"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "63cd332cc9d86be70ebf9d0fcaec879479d23fa12db97dda31ff88bba2677d61"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "245ff6b7449868c5daf84707f01aa35e9ad862d0a48409a92f71da635f07c684"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d7c1df883ebc13cff6cdfd99e62b5872e0f8f7429d94c2c804d58ad1594bae4a"
    sha256 cellar: :any,                 arm64_linux:       "da7c7638bbe4e47c09afbd60990eab170d8f6057f70ac596403ffb20d7053be5"
    sha256 cellar: :any,                 x86_64_linux:      "0db34b9a360b335f73ca6d278f18487ba84505dd816e075b7e8638515804b38c"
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
