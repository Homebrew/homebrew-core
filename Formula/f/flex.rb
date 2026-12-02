class Flex < Formula
  desc "Fast Lexical Analyzer, generates Scanners (tokenizers)"
  homepage "https://github.com/westes/flex"
  url "https://github.com/westes/flex/releases/download/v2.7.15/flex-2.7.15.tar.gz"
  sha256 "662a46fe197e40ce32b88ee562f06e407237b6c45c3b8650008c3d0326be3aa3"
  license "BSD-2-Clause"
  compatibility_version 2

  bottle do
    manifest_sha256 "60ddaaabca39c28f862d583209cddac7ef5acb39c1682b21070207da884696ee"
    sha256 cellar: :any, arm64_golden_gate: "d31592d3f45c5566e692abf29f4eaaf704564415c28d7cdf629726869a6e77de"
    sha256 cellar: :any, arm64_tahoe:       "21d405578fedf4ba3ac199925bd71d5c8bf0d392301b0bbf79f3872edb73c054"
    sha256 cellar: :any, arm64_sequoia:     "1f61e51b573b3197815d6d66b02b769c3d83d7b3c75acdd4f6bb91e0aec18c7f"
    sha256               arm64_linux:       "1f25f58dbb13046d43909874eee983dc759e389999797381a1e9ea5b2261c55b"
    sha256               x86_64_linux:      "6f1febc6d50a82b2646a736a0fa9c8957362a1ab92ac60b2a6bc0c7b10c64a0f"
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
