class Sofka < Formula
  desc "Kubernetes TUI, reimagined in Rust"
  homepage "https://github.com/nklmilojevic/sofka"
  url "https://github.com/nklmilojevic/sofka/archive/refs/tags/v0.42.2.tar.gz"
  sha256 "3a095c9538cc8789f886433fa72ebfa86d40b6334bcc70a9afc086e299fdf546"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "f5b68394ecf8a60d3618c1aa10db250d42429bef01085233ff4d1a547634d565"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2b8efda7a4a086bda31987600975c3e3e8ceae7844fc86cc99615bd457ce32cf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "55e412d1f112e1d3efc8f7c90910f8c4f1f5ad9b9a6f86ed01278689ad35ca8c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c6d4a1e5d8cc314bc0d3d9ba6274b44a07ba7068c13fd42f3529e9cb69b0bf4e"
    sha256 cellar: :any,                 arm64_linux:       "da686372027d2889bfbd191d5ba4f2fbb472845f9f39b2ecf0301677ac6f7f47"
    sha256 cellar: :any,                 x86_64_linux:      "b64c6dd17ec914522b38f9f446a7945768f3125fdcbd2025531a3353e3912819"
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
