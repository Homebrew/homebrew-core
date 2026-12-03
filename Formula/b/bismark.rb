class Bismark < Formula
  desc "Bisulfite read mapper and methylation caller"
  homepage "https://github.com/FelixKrueger/Bismark"
  url "https://github.com/FelixKrueger/Bismark/archive/refs/tags/bismark-rust-v3.6.0.tar.gz"
  sha256 "98dc84c27167fd749f98cf461109aa6cf1341554a0be0dd9d46b89dcf165ad7c"
  license "GPL-3.0-only"
  head "https://github.com/FelixKrueger/Bismark.git", branch: "master"

  livecheck do
    url :stable
    regex(/^bismark-rust-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "c8838d42813cc801c23f7f610d66d7929b01ab8fdc91f32e6037f80ce643e80e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "592f9fc422436137bb26273aa36bf7b0851e041f901a5adedeeda720a91245c3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ba5f61620432375f5dfec8588cd59fcfa391375cc74a932d631b43ca4d132ee5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7afa7542066861d3fb58bc727320fc73f7e06ef9dc69370918ebf29ab3456095"
    sha256 cellar: :any,                 arm64_linux:       "cb632bd993687f2985e8a5eea5f2c5ef6b55a8e543fd928d0c123a597145c43f"
    sha256 cellar: :any,                 x86_64_linux:      "6959c73042ce633eed3a698dde4606880bca09f6b902420220e10f83f461252e"
  end

  depends_on "rust" => :build
  depends_on "bowtie2"
  depends_on "minimap2"

  deny_network_access!

  def fetch
    cd "rust" do
      system "cargo", "fetch", *std_cargo_fetch_args
    end
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "rust/bismark")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/bismark --version")

    (testpath/"genome/chr.fa").write ">chr\n#{"ACGTACACGTGTACGT" * 40}\n"
    system bin/"bismark_genome_preparation", testpath/"genome"
    assert_path_exists testpath/"genome/Bisulfite_Genome"
  end
end
