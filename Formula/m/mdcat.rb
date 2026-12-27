class Mdcat < Formula
  desc "Show markdown documents on text terminals"
  homepage "https://github.com/BIRSAx2/mdcat"
  url "https://github.com/BIRSAx2/mdcat/archive/refs/tags/mdcat-2.21.0.tar.gz"
  sha256 "4063603fe1c7fc913c78dff37c03d58dd4fdc4c2681388e7a9b089fb4866a767"
  license "MPL-2.0"
  head "https://github.com/BIRSAx2/mdcat.git", branch: "main"

  bottle do
    manifest_sha256 "d38198d6496ea0a4fa6365ef5f4d8af69d5705ed9614748c022db383473a119c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a51d2cbe34eb8964b210b6678e9041190a8a110de0030c6d7a017649867cddca"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8cd8be3a1a359089712c7d9afd05c7407b474b33bf29f039a84d16a4503d4f11"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "19973e5c2ef9b6ba2d750b456ee69e6403db9fce990aa1d67acbc6c2a1512eaa"
    sha256 cellar: :any,                 arm64_linux:       "4bbc8204ca2714f8c35739326561b99b8e75f43b6cfde1f22ffe4b3577dcf549"
    sha256 cellar: :any,                 x86_64_linux:      "779b13f9029f1c522eadea1521615870b2ca025d38f52d83a20c6b24e563e174"
  end

  depends_on "asciidoctor" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  uses_from_macos "curl"

  on_linux do
    depends_on "openssl@4"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    # https://github.com/BIRSAx2/mdcat?tab=readme-ov-file#packaging
    generate_completions_from_executable(bin/"mdcat", shell_parameter_format: "--completions=")
    system "asciidoctor", "-b", "manpage", "-a", "reproducible", "-o", "mdcat.1", "mdcat.1.adoc"
    man1.install Utils::Gzip.compress("mdcat.1")
  end

  test do
    (testpath/"test.md").write <<~MARKDOWN
      _lorem_ **ipsum** dolor **sit** _amet_
    MARKDOWN
    output = shell_output("#{bin}/mdcat --no-colour test.md")
    assert_match "lorem ipsum dolor sit amet", output
  end
end
