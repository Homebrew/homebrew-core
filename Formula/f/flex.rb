class Flex < Formula
  desc "Fast Lexical Analyzer, generates Scanners (tokenizers)"
  homepage "https://github.com/westes/flex"
  url "https://github.com/westes/flex/releases/download/v2.7.14/flex-2.7.14.tar.gz"
  sha256 "54dac3d7ae3852a0eb863e28beb14d7e9125b53c830dd4d60b1e5b42c62d9acc"
  license "BSD-2-Clause"
  compatibility_version 2

  bottle do
    manifest_sha256 "91326c74ff6b52a58247d30aa6ca6266b824705701f21394ba3fc9c53a52ea55"
    sha256 cellar: :any, arm64_golden_gate: "31bb6883c444fe071208fd7399a4bef5d713399617df0159c41325045bb4aff0"
    sha256 cellar: :any, arm64_tahoe:       "317db870c043c776095e671a7974fcfff30b373770eb35d89bcc3c9e8902827b"
    sha256 cellar: :any, arm64_sequoia:     "8ed797646e11c18df6d090d09d20ea894ed5dae6f15a9f9b4fd6411477bc87fa"
    sha256               arm64_linux:       "d4413ea43e4d7cf72a0f1f687584bf95b8589efb06906fd242f757ad1bc3434d"
    sha256               x86_64_linux:      "3d04b985480b7ad2845a456c35761e27ea6f3e2b8c91e7474cebd1fe80e5950f"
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

    # Fix segmentation fault during install on Ubuntu 18.04 (caused by glibc 2.26+),
    # remove with the next release
    ENV.append "CPPFLAGS", "-D_GNU_SOURCE" if OS.linux?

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
