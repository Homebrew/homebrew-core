class Flex < Formula
  desc "Fast Lexical Analyzer, generates Scanners (tokenizers)"
  homepage "https://github.com/westes/flex"
  url "https://github.com/westes/flex/releases/download/v2.7.21/flex-2.7.21.tar.gz"
  sha256 "f85b538f997f50e3f391b87d051021aad41c4335b61a43bf82e82659044bb361"
  license "BSD-2-Clause"
  compatibility_version 2

  bottle do
    manifest_sha256 "8e9e1bb6c728bdf35ea0fcdb24ad4a62487d89039f514c82cfd97739ac8f77c5"
    sha256 cellar: :any, arm64_golden_gate: "531fdab200f1ff88f540717147cca7d140f193c1547ef5036e9bedf9b8c087c3"
    sha256 cellar: :any, arm64_tahoe:       "ec3bc6e45ec1175bcd2cb813657ce5e848ae020244c9ed56e2e0a6513b0b9295"
    sha256 cellar: :any, arm64_sequoia:     "b9784f278789ad6ecc06ad61e9fe8c9ec566c3cc404f722fca628b5d4208a535"
    sha256               arm64_linux:       "d4a24be7109a8a1cbf5a74a52bb4242342a468492d913e3eea2e99faa4539370"
    sha256               x86_64_linux:      "2dd3c4293fbd54a9f038c65e5ae6c33d7d5a10046c2305e57c8f85be8dbb96d2"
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
