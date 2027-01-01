class Flex < Formula
  desc "Fast Lexical Analyzer, generates Scanners (tokenizers)"
  homepage "https://github.com/westes/flex"
  url "https://github.com/westes/flex/releases/download/v2.7.29/flex-2.7.29.tar.gz"
  sha256 "5918cd4acfdf467bb0e22ea5ccec55e863461f451ee3c8209990ac81aa52eb5a"
  license "BSD-2-Clause"
  compatibility_version 2

  bottle do
    manifest_sha256 "274f9958c51fa1d8ceaffd018260cec75fc5eeffc6f08886412e3d7568e5ffc6"
    sha256 cellar: :any, arm64_golden_gate: "91d4eecb39fe65e098aa30c24433eaba0c24596fa74dd0de52f4bdd76bab0323"
    sha256 cellar: :any, arm64_tahoe:       "322b10600ab1bdf074ac923d40b6f1940f8d64848b2252511bee53cbad405119"
    sha256 cellar: :any, arm64_sequoia:     "e9fadfbc3b777151a9040a9ead412399098fc921455142addf347844df317304"
    sha256               arm64_linux:       "73b363d2a228892dbf881518c6f2939cbf75b5d48506371bf46bf7cf714f2477"
    sha256               x86_64_linux:      "3cd2287da4d12e056164275d1c707dd39a9431aca1ecd43a9f108d478ff7c4f3"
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
