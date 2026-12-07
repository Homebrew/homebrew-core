class Camlpdf < Formula
  desc "OCaml library for reading, writing and modifying PDF files"
  homepage "https://github.com/johnwhitington/camlpdf"
  url "https://github.com/johnwhitington/camlpdf/archive/refs/tags/v2.9.4.tar.gz"
  sha256 "7537e41ca837f0f0eeeee9b29b7a074cd566dbca8d5bad165b1bc3f3ef5745ec"
  license "LGPL-2.1-only" => { with: "OCaml-LGPL-linking-exception" }
  compatibility_version 1

  bottle do
    manifest_sha256 "421b4fc327d653def68a2c8888c1c41ba8a9c491cf0677addfc0e13a05c1e1f0"
    sha256 cellar: :any, arm64_golden_gate: "8bc6ba8989c40ad1b08b1605cb7a07a149b728aed42371ec9507f8635fe23b0d"
    sha256 cellar: :any, arm64_tahoe:       "c0b0420b32080af825327a858f856b910323152d5cb12bed4860533084c37b32"
    sha256 cellar: :any, arm64_sequoia:     "17a649bff475c32e2af07601960a19f0bcf4ffb5ac9a6707db5e234a9c994f79"
    sha256 cellar: :any, arm64_linux:       "8c217ae82b231cbd44a6623fe6b5b24f40b968d4fa52cb66415782e4a2fd27cc"
    sha256 cellar: :any, x86_64_linux:      "139fe9dd8f41edba50e0ac8753fc8c34bde01e3ec17de0077bac701331b94304"
  end

  depends_on "ocaml-findlib" => :build
  depends_on "ocaml"

  deny_network_access!

  def install
    # For OCamlmakefile
    ENV.deparallelize

    # Work around for https://github.com/Homebrew/homebrew-test-bot/issues/805
    if ENV["HOMEBREW_GITHUB_ACTIONS"] && !(Formula["ocaml-findlib"].etc/"findlib.conf").exist?
      ENV["OCAMLFIND_CONF"] = formula_opt_libexec("ocaml-findlib")/"findlib.conf"
    end

    ENV["OCAMLFIND_DESTDIR"] = lib/"ocaml"

    (lib/"ocaml").mkpath
    cp formula_opt_lib("ocaml")/"ocaml/Makefile.config", lib/"ocaml"

    # install in #{lib}/ocaml not #{HOMEBREW_PREFIX}/lib/ocaml
    inreplace lib/"ocaml/Makefile.config" do |s|
      s.change_make_var! "prefix", prefix
    end

    system "make"
    (lib/"ocaml/stublibs").mkpath # `make install` assumes this directory exists
    system "make", "install", "STDLIBDIR=#{lib}/ocaml"

    rm lib/"ocaml/Makefile.config" # avoid conflict with ocaml
  end

  test do
    (testpath/"test.ml").write "Pdfutil.flprint \"camlpdf\""
    system formula_opt_bin("ocaml")/"ocamlopt", "-I", lib/"ocaml/camlpdf", "-I",
           formula_opt_lib("ocaml")/"ocaml", "-o", "test", "camlpdf.cmxa",
           "test.ml"
    assert_match "camlpdf", shell_output("./test")
  end
end
