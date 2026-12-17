class Tfsort < Formula
  desc "CLI to sort Terraform variables and outputs"
  homepage "https://github.com/AlexNabokikh/tfsort"
  url "https://github.com/AlexNabokikh/tfsort/archive/refs/tags/v0.9.0.tar.gz"
  sha256 "d6d1177f1f688bf6947afde83094002712ebd9dfbb0910257147e25623710d52"
  license "Apache-2.0"
  head "https://github.com/AlexNabokikh/tfsort.git", branch: "master"

  bottle do
    manifest_sha256 "b5111387e72cc9436b84aad03ca80ce6fb0405b2b0c71a288560e387ba03ea7a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "de5251b6a93495470952bfdeb5cca5089c38a228c3407b21eb3ee61757f965c6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "de5251b6a93495470952bfdeb5cca5089c38a228c3407b21eb3ee61757f965c6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "de5251b6a93495470952bfdeb5cca5089c38a228c3407b21eb3ee61757f965c6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1d96c8b4174f1c0df829d0222599201a3702d199441ced54202aedf7d308da25"
    sha256 cellar: :any,                 x86_64_linux:      "026af88ad09b5451ffe19f5a99a7163eeb60c681502fa100b9f8fa00ca9fcafb"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version} -X main.commit=#{tap.user} -X main.date=#{time.iso8601}"
    system "go", "build", *std_go_args(ldflags:)

    # install testdata
    pkgshare.install "internal/hclsort/testdata"
  end

  test do
    cp_r pkgshare/"testdata/.", testpath

    assert_empty shell_output("#{bin}/tfsort invalid.tf 2>&1")

    system bin/"tfsort", "valid.tofu"
    assert_equal (testpath/"expected.tofu").read, (testpath/"valid.tofu").read
  end
end
