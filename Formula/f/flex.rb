class Flex < Formula
  desc "Fast Lexical Analyzer, generates Scanners (tokenizers)"
  homepage "https://github.com/westes/flex"
  url "https://github.com/westes/flex/releases/download/v2.7.29/flex-2.7.29.tar.gz"
  sha256 "5918cd4acfdf467bb0e22ea5ccec55e863461f451ee3c8209990ac81aa52eb5a"
  license "BSD-2-Clause"
  compatibility_version 2

  bottle do
    manifest_sha256 "491014adc4f1352655b107fb595520b4076e8bc930fe00bb042699c083e1fc04"
    sha256 cellar: :any, arm64_golden_gate: "1c0e1645cb3860edbccf8568c8c12107d496a75c76a6a94c5cb1952c99aef7f7"
    sha256 cellar: :any, arm64_tahoe:       "e63053ff70d8d8804958c8f9972c4273b8312a132d5a6e91a18eacf5ea5dbb84"
    sha256 cellar: :any, arm64_sequoia:     "e236c943317d51073be6540ca92f828d132c7b1b280dcb242957e67ee74fac5c"
    sha256               arm64_linux:       "77a3f8089a05a3c9f37496d31af7eda88933fc7afc4a8e33ad9c143ea99344de"
    sha256               x86_64_linux:      "2e5a188387051264a411ff5dc5627608c0bc37ebbae2e6fe06f20df203ee7b95"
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
