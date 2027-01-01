class Flex < Formula
  desc "Fast Lexical Analyzer, generates Scanners (tokenizers)"
  homepage "https://github.com/westes/flex"
  url "https://github.com/westes/flex/releases/download/v2.7.31/flex-2.7.31.tar.gz"
  sha256 "ace70dc21e7a2d7632208f56a80520a578ed7fc174d3215d8cf611027261cb89"
  license "BSD-2-Clause"
  compatibility_version 2

  bottle do
    manifest_sha256 "b7db38ea4822804708e876eafbcb836788936ed7e132283e42c02ad9764816c8"
    sha256 cellar: :any, arm64_golden_gate: "bd7ef358b8d2bc39138580516b18f0f2077845dc716824fd8d3abae09d8cebce"
    sha256 cellar: :any, arm64_tahoe:       "2c0a21dd4b4500e8b146d8b26ac91ba4d22d531b2ab8538874200cebe4750fcc"
    sha256 cellar: :any, arm64_sequoia:     "45a4e5e8e16a77db884dd652c477d7532b57331080f2a34322bfc16847937f5b"
    sha256               arm64_linux:       "dd6cab4f16d20a3103fb8cb52ab16c5652980d2e931c561e6cf336a7f8ce472f"
    sha256               x86_64_linux:      "b48a60bb3bf8fd307157fb529254e0aebb9d1f94c194b4488a44ac4b21c43f56"
  end

  head do
    url "https://github.com/westes/flex.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build

    # https://github.com/westes/flex/issues/294
    depends_on "gnu-sed" => :build

    depends_on "libtool" => :build
    depends_on :macos # Needs a pre-existing `flex` to bootstrap.
  end

  keg_only :provided_by_macos

  depends_on "help2man" => :build

  uses_from_macos "bison" => :build
  uses_from_macos "m4"

  on_macos do
    depends_on "gettext"
  end

  deny_network_access!

  def install
    if build.head?
      ENV.prepend_path "PATH", formula_opt_libexec("gnu-sed")/"gnubin"

      system "./autogen.sh"
    end

    system "./configure", *std_configure_args,
                          "--disable-silent-rules",
                          "--enable-shared"
    system "make", "install"
    bin.install_symlink "flex" => "lex"
  end

  test do
    (testpath/"test.flex").write <<~FLEX
      CHAR   [a-z][A-Z]
      %%
      {CHAR}+      printf("%s", yytext);
      [ \\t\\n]+   printf("\\n");
      %%
      int main()
      {
        yyin = stdin;
        yylex();
      }
    FLEX
    system bin/"flex", "test.flex"
    system ENV.cc, "lex.yy.c", "-L#{lib}", "-lfl", "-o", "test"
    assert_equal <<~EOS, pipe_output("./test", "Hello World\n")
      Hello
      World
    EOS
  end
end
