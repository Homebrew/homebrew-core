class Flex < Formula
  desc "Fast Lexical Analyzer, generates Scanners (tokenizers)"
  homepage "https://github.com/westes/flex"
  url "https://github.com/westes/flex/releases/download/v2.7.23/flex-2.7.23.tar.gz"
  sha256 "e1d2d21df1d25b3f4a3f3fc0e4af728b22f829161a906369c9495c5673330130"
  license "BSD-2-Clause"
  compatibility_version 2

  bottle do
    manifest_sha256 "05ba991063194056dd2bf06b8ef66d45e60eb78d55bf2489052ee1da4740e34e"
    sha256 cellar: :any, arm64_golden_gate: "aa2ee2bfdb3e1a78d3c9c9c303d4641d9bd65b87f4f36fd893b024ceb3c8c37c"
    sha256 cellar: :any, arm64_tahoe:       "a36d945a82e8198fbee02d238403b1dc97e6bb19fe4990bba71a596938bbf32f"
    sha256 cellar: :any, arm64_sequoia:     "24364a46cf541c5f9edf1c3495989624dbb6fe94c3035bc310bf87fef8099457"
    sha256               arm64_linux:       "12c856e9758e7c8c0a611fcf1dcbdb9c04399e438aed189e19be4ec6bd84db8e"
    sha256               x86_64_linux:      "63e78be8d3098afc892b205df279ad91ae2185271bedae51c175e7cb226c363b"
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
