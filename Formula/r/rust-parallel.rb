class RustParallel < Formula
  desc "Run commands in parallel with Rust's Tokio framework"
  homepage "https://github.com/aaronriekenberg/rust-parallel"
  url "https://github.com/aaronriekenberg/rust-parallel/archive/refs/tags/v1.25.1.tar.gz"
  sha256 "a47dc1809c96b0316d2d717481fc84a88e8b0f00b90bcb8ec37c876014c453fc"
  license "MIT"

  bottle do
    manifest_sha256 "e4c221cc81bdb23bfd3f95846e2d17cc2365f314a8e628c9cb41ae26e3570424"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8648a4101c9d393c8994c25e9f430d13dd3b8002d986d1f9fee4fb74378722f5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "53c858bb80c5497e8c7e9bd76682d2682fc81a2ecad3c9ba7fe6dba3fbe32cbf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "dae65a88bcbccfad497de607dc65e46034fd918841fcda74e1946c19f60855e1"
    sha256 cellar: :any,                 arm64_linux:       "a24d7462ea269556a73881774e61071431825c466bb584e65a794cc0d227fbd2"
    sha256 cellar: :any,                 x86_64_linux:      "2c0eca2b7722a0f6ecca2143b0bada3631dc35e2ba7b8fcb9e2feee09de7a1ed"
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
