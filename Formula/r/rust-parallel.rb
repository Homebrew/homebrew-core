class RustParallel < Formula
  desc "Run commands in parallel with Rust's Tokio framework"
  homepage "https://github.com/aaronriekenberg/rust-parallel"
  url "https://github.com/aaronriekenberg/rust-parallel/archive/refs/tags/v1.25.0.tar.gz"
  sha256 "14c1e1a4d160f1e5cfac12c9003d4c713215633ce7b978d99d2b9e7fa6bcbbf5"
  license "MIT"

  bottle do
    manifest_sha256 "ae65eaf607ab7784c09e45f8bcc9f0d783eb09ad20a03c66cec5e12299d7b801"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fed3b3dbe4544577ec3705f6ee546d21bb30f813f2b254f384ff656120541ab1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e3518b7cf9802be67726cbe873d4d2b5acb468a51bf4f27cd5ed40630dcaa6d2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8594e9c9c528d65728fb83d33966b8fc23ff68b3e5171bab8b55fa40c29b993f"
    sha256 cellar: :any,                 arm64_linux:       "f04146b84cbb051270c740f0aff2834b7e1d6638e11e9551f93707930ff23d6f"
    sha256 cellar: :any,                 x86_64_linux:      "6c4f4f1560767396cda7b1ce7454fbe0950f2e2f3fdb6f84288253e58fc7cbb9"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    testdata = testpath/"seq"
    testdata.write(1.upto(3).to_a.join("\n"))
    testcmd = "rust-parallel -i #{testdata} echo"
    testset = Array.new(10) { pipe_output(testcmd) }
    refute_equal testset.size, testset.uniq.size
  end
end
