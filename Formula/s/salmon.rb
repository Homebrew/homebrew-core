class Salmon < Formula
  desc "Transcript-level quantification from RNA-seq reads"
  homepage "https://github.com/COMBINE-lab/salmon"
  url "https://github.com/COMBINE-lab/salmon/archive/refs/tags/v2.14.0.tar.gz"
  sha256 "a16d021ec33a3954a084414a55803df9b05943181f32e0cc4255d431f3fb69e2"
  license "BSD-3-Clause"
  compatibility_version 1
  head "https://github.com/COMBINE-lab/salmon.git", branch: "master"

  bottle do
    manifest_sha256 "9a5c57a47d4efd8c260c61d65bcbbffa42b4cabe4fe30358cb12973d5fa27776"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bb8dc6793b6846f57b81e965dae58aeec02fe123a121db0932173963303f6dce"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "150d723e2883072f777948884c7894055a8b7998c7107d8c2e96b38213bd6a45"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "81e7ef21338fd8806dc735367b177c5e4fb88ead92192ae1ffa3f1ef8cb1d900"
    sha256 cellar: :any,                 arm64_linux:       "70120f65a70fcd238433ac5dd229780921d587a81438b15e5c89678225a9e433"
    sha256 cellar: :any,                 x86_64_linux:      "39c6f1bc35741ad3b5f8623a701f0ecf86b9d7fc0c8bcbed87ba7f40edd74443"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/salmon-cli")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/salmon --version")

    (testpath/"txome.fa").write ">t0\n#{"ACGTACGTACGTACGTACGTACGTACGTACGTACGTACGTACGTACGT" * 4}\n"
    system bin/"salmon", "index", "-t", "txome.fa", "-i", "idx", "-k", "31"
    assert_predicate testpath/"idx", :directory?
  end
end
