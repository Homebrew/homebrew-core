class Salmon < Formula
  desc "Transcript-level quantification from RNA-seq reads"
  homepage "https://github.com/COMBINE-lab/salmon"
  url "https://github.com/COMBINE-lab/salmon/archive/refs/tags/v2.12.0.tar.gz"
  sha256 "af408eaeeb08274e65ada719c5e5a9ad79b15c5a51c7590f81ef2a66b2d3571c"
  license "BSD-3-Clause"
  compatibility_version 1
  head "https://github.com/COMBINE-lab/salmon.git", branch: "master"

  bottle do
    rebuild 1
    manifest_sha256 "27b0b475c3443730963e2768b21a0f694c632c9752beb5d7544cab0feff00818"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ed91b6b895155217e2725ad61e1e798acb320bf4fcb27980397ab74e306e8787"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9c563bb4d20062cde47897cebe30e023f1da4e83dc35988419f045460e46de5b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "85d904baf9577a2cb31368851eab51514d01ad20ae75ffd9b8361230c404a2a2"
    sha256 cellar: :any,                 arm64_linux:       "3552ac50bb4d9e81184ce94d2b14984b24963975ba3bb53fafedf3eefa9cbbe6"
    sha256 cellar: :any,                 x86_64_linux:      "63223aaea7a1f747d5812574cc989ae2d779c86da3025615817ddc7136a22687"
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
