class Flex < Formula
  desc "Fast Lexical Analyzer, generates Scanners (tokenizers)"
  homepage "https://github.com/westes/flex"
  url "https://github.com/westes/flex/releases/download/v2.7.17/flex-2.7.17.tar.gz"
  sha256 "5b3d69694b28bbbe74563a3075fadfceae0c9f8ac2a092b1aaee5a70e067cdcd"
  license "BSD-2-Clause"
  compatibility_version 2

  bottle do
    manifest_sha256 "929eb6aa7045fad7e23b07035b9361aed50df5b948a8bad90e216641067c368d"
    sha256 cellar: :any, arm64_golden_gate: "3ad20b709d72d63dab3a2128386db04e8e8bd4f997ba918da86e0d3d665718d0"
    sha256 cellar: :any, arm64_tahoe:       "823af9666785c9c00f1230cb18ad957dc84baccf539c4c8456ef82f4f3516c49"
    sha256 cellar: :any, arm64_sequoia:     "2b08da0e6944c0edfdd5a2905898bb9d6f837c9d7e73ac9fcbd4176437fac591"
    sha256               arm64_linux:       "2bf6346d9dc611cc8c70ee04bed68aac76655a4d48c9f8711aefe74e17655b27"
    sha256               x86_64_linux:      "503f725094e8b42be3becad9b81b2b63ec189bb5a069506541fd0e22cd4bc86e"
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
