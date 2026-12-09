class Flex < Formula
  desc "Fast Lexical Analyzer, generates Scanners (tokenizers)"
  homepage "https://github.com/westes/flex"
  url "https://github.com/westes/flex/releases/download/v2.7.18/flex-2.7.18.tar.gz"
  sha256 "c4c3c44ba8b8688b5004224a4667ba86a5a896b513ed67559bc63f474e58f261"
  license "BSD-2-Clause"
  compatibility_version 2

  bottle do
    manifest_sha256 "e2065be0ea1a2e5ed82bd3353f159576e40c963c46da84f23f512af89f704b20"
    sha256 cellar: :any, arm64_golden_gate: "d4d5bd383bef27bd8e370886c266b3e02a8556e0893028ebc8a98f70c18a880b"
    sha256 cellar: :any, arm64_tahoe:       "8e68a6aaf498c1ea057ae166d1caf369954e1a08981b6d6b6a957ffe6c501c41"
    sha256 cellar: :any, arm64_sequoia:     "4d4b9fd6d31fa075a3907b586630ed323b016969e9bd63011bde7bd408e7d109"
    sha256               arm64_linux:       "1c40a10947aedbe48f022f74e2a97d03ee256832be5c7ef1ebf9f05f7b20c3bd"
    sha256               x86_64_linux:      "c985583e2831094de1758b948c3637cd070f5c0a881257225c57cfe294066b2e"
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
