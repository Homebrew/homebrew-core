class Flex < Formula
  desc "Fast Lexical Analyzer, generates Scanners (tokenizers)"
  homepage "https://github.com/westes/flex"
  url "https://github.com/westes/flex/releases/download/v2.7.28/flex-2.7.28.tar.gz"
  sha256 "9e50e2b0180a73633dfce3762d6dfb4e3a7cda2381871dac51ac3849569a1b85"
  license "BSD-2-Clause"
  compatibility_version 2

  bottle do
    manifest_sha256 "f49fa4884858fc61c2c5a3cf12230e82ca2b12d1d7542eb2a29c48ae8cd5d17c"
    sha256 cellar: :any, arm64_golden_gate: "ab2e826316f2965f980c2cea309bc695e4f93619d92a481588d9a9d16dabc48e"
    sha256 cellar: :any, arm64_tahoe:       "8e7ea04db0bbcec12e32feb9cabb8f98177194bbc87309be3a65c6d992670fef"
    sha256 cellar: :any, arm64_sequoia:     "bd965a391562942be3153793fa7995d15392efa0c35f0363962bd7f6fa0b5fba"
    sha256               arm64_linux:       "2d8b3a32297ea0d6647aadad5f9e33483bd3db8bfab99f737222c01ab1119962"
    sha256               x86_64_linux:      "16b831e179f992f40fcfa8748fbd8ebeb4f08c21991a97c7a62d50b221d04dc9"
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
