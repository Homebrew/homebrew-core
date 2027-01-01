class Seqkit < Formula
  desc "Cross-platform and ultrafast toolkit for FASTA/Q file manipulation in Golang"
  homepage "https://bioinf.shenwei.me/seqkit"
  url "https://github.com/shenwei356/seqkit/archive/refs/tags/v2.15.0.tar.gz"
  sha256 "a4f9535f6629cc690659f52818a2789a018a17043fed09332ba12a81589292d8"
  license "MIT"
  head "https://github.com/shenwei356/seqkit.git", branch: "master"

  bottle do
    manifest_sha256 "648aae851330ba530a798339a8581bd603d19863a5fd5ce194edcb0748ad1ccd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7c01da9ba63b0dec4be0958d113c50d9443c833bdc8d9631593b41ca22a5cfb7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7c01da9ba63b0dec4be0958d113c50d9443c833bdc8d9631593b41ca22a5cfb7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7c01da9ba63b0dec4be0958d113c50d9443c833bdc8d9631593b41ca22a5cfb7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "38ed9a3df52093c0b2834be97d2ec4286ea3afa968f333a327d673b8689241f8"
    sha256 cellar: :any,                 x86_64_linux:      "c8e42cf1c8c34b86455948bcdd97bea1ef510951221d2d8bc548b81a2a2176bc"
  end

  depends_on "go" => :build

  resource "homebrew-testdata", :test do
    url "https://raw.githubusercontent.com/shenwei356/seqkit/e37d70a7e0ca0e53d6dbd576bd70decac32aba64/tests/seqs4amplicon.fa"
    sha256 "b0f09da63e3c677cc698d5cdff60e2d246368263c22385937169a9a4c321178a"
  end

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./seqkit"

    # generate_completions_from_executable(bin/"seqkit", "genautocomplete", "--shell")
    # We do this because the command to generate completions doesn't print them
    # to stdout and only writes them to a file
    system bin/"seqkit", "genautocomplete", "--shell", "bash", "--file", "seqkit.bash"
    system bin/"seqkit", "genautocomplete", "--shell", "zsh", "--file", "_seqkit"
    system bin/"seqkit", "genautocomplete", "--shell", "fish", "--file", "seqkit.fish"
    bash_completion.install "seqkit.bash" => "seqkit"
    zsh_completion.install "_seqkit"
    fish_completion.install "seqkit.fish"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/seqkit version")

    resource("homebrew-testdata").stage do
      assert_equal ">seq1\nCCCACTGAAA",
      shell_output("#{bin}/seqkit amplicon --quiet -F CCC -R TTT seqs4amplicon.fa").strip
    end
  end
end
