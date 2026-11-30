class Flex < Formula
  desc "Fast Lexical Analyzer, generates Scanners (tokenizers)"
  homepage "https://github.com/westes/flex"
  url "https://github.com/westes/flex/releases/download/v2.7.13/flex-2.7.13.tar.gz"
  sha256 "f4bf0b01ab663e38051c66b84418138ed6b8b1f84262d655703f710cc0bfa549"
  license "BSD-2-Clause"
  compatibility_version 2

  bottle do
    manifest_sha256 "a5240f3a1672deb97e340b2605a5520f86ed5a5bbf5a7e36d7b44cc0af731da4"
    sha256 cellar: :any, arm64_golden_gate: "69d7c0de93d5128ac594b2f02cbd5b50e9423390cb309b1aeb45d086d92f4657"
    sha256 cellar: :any, arm64_tahoe:       "facc8df324b102fbbe3bbd0620171142955d49db987a7973f0ad820ee7988cab"
    sha256 cellar: :any, arm64_sequoia:     "95ac685fd72a2d2a2335e1a8173f946b5bd39a09d1a6b2662d28b110a55367a9"
    sha256               arm64_linux:       "5dd599cca3f1e8946a3a9ca6f05318b7871f49e658468c038d8abfdb79b269f5"
    sha256               x86_64_linux:      "174f92edb20ee1f89dc0b9ec6046a35c6c9cd7783b182d313191e3f44e38c4d4"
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
