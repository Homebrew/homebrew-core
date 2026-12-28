class RustParallel < Formula
  desc "Run commands in parallel with Rust's Tokio framework"
  homepage "https://github.com/aaronriekenberg/rust-parallel"
  url "https://github.com/aaronriekenberg/rust-parallel/archive/refs/tags/v1.26.0.tar.gz"
  sha256 "c79d2b25f147c52ab34e095268224f502d6a98169b6524441613f370d1ddd77f"
  license "MIT"

  bottle do
    manifest_sha256 "c04cb9bacb6636f21fac54f45d7cae6dd3c43fc3eab668dc39d4d171882187f3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "75fbdac68ba3ea3d4cb5647819ecb57536cbb4dec6c0a22e4846a203d55bd09b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d39ae77baefc856b728d556cb11f50bc1eb9c1a50cfdf192b69d352692c68572"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b3e838b00b31ceb5902ea590408e08b6ec98bc71700b2c4f35e842e826204bb2"
    sha256 cellar: :any,                 arm64_linux:       "141802f578a73c4e70d60c48e2a167a3a5621e3f1386055d821078b34a3814b7"
    sha256 cellar: :any,                 x86_64_linux:      "2283e6dacc511641e6ba49ac97e86b76f5db2b2fd153f0ce7938dca10386a934"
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
