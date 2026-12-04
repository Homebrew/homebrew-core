class Flex < Formula
  desc "Fast Lexical Analyzer, generates Scanners (tokenizers)"
  homepage "https://github.com/westes/flex"
  url "https://github.com/westes/flex/releases/download/v2.7.16/flex-2.7.16.tar.gz"
  sha256 "ec52ad260f390102c834593e2a2de0d33e9acf3ce0434fb1c77c1bdaf0b1ad27"
  license "BSD-2-Clause"
  compatibility_version 2

  bottle do
    manifest_sha256 "0a6f3d3522818b6ac4d19b837907095bc665d1ed00b163182cbc6c265de90a4f"
    sha256 cellar: :any, arm64_golden_gate: "c8162b34a172759bf41d8ad3ace61eec5bd57b4c3a4befe01395ad337db31da4"
    sha256 cellar: :any, arm64_tahoe:       "934cac2db5f5ebbdca0b87d80064ac3096cfbe2c45e5d2406e7f63d695b086d7"
    sha256 cellar: :any, arm64_sequoia:     "dfc21c772f42ab9f40aa16fdcb21f6fc4149cf6eb26496a99e25d9a302ac8373"
    sha256               arm64_linux:       "50909b34593c0f296a94fa99ac565791dc7e771658f77beeea9934381f75dfea"
    sha256               x86_64_linux:      "64415b2adbddc5c736657fde6dde75041ad388be8dd9c2999ed9752db8be9076"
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
