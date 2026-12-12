class Salmon < Formula
  desc "Transcript-level quantification from RNA-seq reads"
  homepage "https://github.com/COMBINE-lab/salmon"
  url "https://github.com/COMBINE-lab/salmon/archive/refs/tags/v2.13.0.tar.gz"
  sha256 "735101f6091a0f61885d505a42fab5feb7922bff7882d0e0a62d960d4de54c40"
  license "BSD-3-Clause"
  compatibility_version 1
  head "https://github.com/COMBINE-lab/salmon.git", branch: "master"

  bottle do
    manifest_sha256 "b8a33c9f2cb9a628b6d0a0c25d10b0582fedf2fd69eb8c4e96aeb52512a6f5e8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1ff160fd8342d2d06f16bc704605a35fdf068309ad85ab99179f35b032eaf20d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bfd0f8c58c6758ecf190efe0bca36cb0d65a30895541be7634cd482826ed9616"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9531b423320df5f06bc2fee27ce164fd3358f10faf5446a142fee95d5c216688"
    sha256 cellar: :any,                 arm64_linux:       "c6c37ea23592a402fca6908d2656eb2d04cbe5dd3682443416d23f77ae7f0795"
    sha256 cellar: :any,                 x86_64_linux:      "1fecc6af70ed40b41be4aee40467be64052cbc8adbe4c47417923bc2f710d443"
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
