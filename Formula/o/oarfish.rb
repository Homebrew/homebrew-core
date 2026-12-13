class Oarfish < Formula
  desc "Long read RNA-seq quantification"
  homepage "https://github.com/COMBINE-lab/oarfish"
  url "https://static.crates.io/crates/oarfish/oarfish-0.14.0.crate"
  sha256 "6fbf6103bafc175b3ab26237ba65b251ec7c25fbf641982a5baa2c34e63e5b14"
  license "BSD-3-Clause"
  head "https://github.com/COMBINE-lab/oarfish.git", branch: "main"

  bottle do
    manifest_sha256 "d3292630eebb65b0fad669e16ef2c6db1a17d7d10c984facad79d6d04ba54902"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "589c49ad1f7e95492f4cf03cb94ee6169b67183f25bc766474b5020878c926f8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d7d121aa5d9b0d96f3501af3b04d34a0690c28db7377d311c224475716ff397e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a3431821384e1049c4555000ba2886817d7bebacbfb83873fe3478a0ba4b3b2f"
    sha256 cellar: :any,                 arm64_linux:       "90b671a758e807f275a118aab0a3ae31727f108183579a43cbe119016508e380"
    sha256 cellar: :any,                 x86_64_linux:      "92d3f2d9538e5ce165ea8eb2aa5c61482c3046fa5fe3063294823b80504b112e"
  end

  depends_on "rust" => :build

  uses_from_macos "bzip2"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "generate-lockfile" if build.head?
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/oarfish --version")

    random = Random.new(1)
    transcripts = (1..3).map do |i|
      sequence = Array.new(1000) { "ACGT"[random.rand(4)] }.join
      ">tx#{i}\n#{sequence}\n"
    end
    (testpath/"test.fasta").write transcripts.join
    system bin/"oarfish", "--reads", "test.fasta", "--annotated", "test.fasta",
                          "--seq-tech", "ont-cdna", "--output", "sample"
    assert_match "tx1\t1000\t1", (testpath/"sample.quant").read
  end
end
