class Textql < Formula
  desc "Execute SQL against structured text like CSV or TSV"
  homepage "https://dinedal.github.io/textql/"
  url "https://github.com/dinedal/textql/archive/refs/tags/v2.1.0.tar.gz"
  sha256 "7c0adbfbc918ca3d2930cdb4aeb659470b3a5a880deebb370224f85f74d85fff"
  license all_of: [
    "MIT",
    "BSD-3-Clause", # sqlparser/
  ]

  bottle do
    manifest_sha256 "d9489e0ec7c68ec831e3ccf455c4cad77b27639650790b751417f6e92eedda1c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4b2405670104a19de3fd26f343af78cf2b892809502c7a79b045612a80919be6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "74640001cc078bcfa95c8c1f186ff23fae3d19c6ef9da5fa7fcd97355f64c385"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b4d54a1151e30d67ef51bd827d16113e77438f2a45a4ed759ca90539a256fc03"
    sha256 cellar: :any,                 arm64_linux:       "1d6b26652430f9d51691e38213694b9e9d74f15bdd7238454a93553c9d95e134"
    sha256 cellar: :any,                 x86_64_linux:      "518df1b24b2ce0983ac6ab81d88661167f52f932cd351ef06f571520621db85b"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?
    system "go", "build", *std_go_args
    man1.install "man/textql.1"
  end

  test do
    assert_equal "3\n",
      pipe_output("#{bin}/textql -sql 'select count(*) from stdin'", "a\nb\nc\n")
  end
end
