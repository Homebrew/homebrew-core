class RocqMicromegaPlugin < Formula
  desc "Micromega decision procedures plugin for the Rocq prover"
  homepage "https://github.com/rocq-community/micromega-plugin"
  url "https://github.com/rocq-community/micromega-plugin/archive/refs/tags/v1.1.2.tar.gz"
  sha256 "329fa0bf74a353deca8c0443b4a143f9072430e2c72e6f2c9136631f1ebe537f"
  license "LGPL-2.1-only"
  compatibility_version 2

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "0fa0cb690701238221f7258706cef9d3e8e7d2c9b7e115920dc2c95e4113635e"
    sha256 cellar: :any, arm64_golden_gate: "4b61122933daf696aba011bbf672e659c06797cc0b47b72100070ddf11facc7c"
    sha256 cellar: :any, arm64_tahoe:       "72299b6cf652119400036cdf1a4cc790bc233609c940e43975f8360ec8cb7241"
    sha256 cellar: :any, arm64_sequoia:     "c299c9706a5f5c24d579f34d8c01eeacbcb414f997fcb027669f0d74a99a4380"
    sha256 cellar: :any, arm64_linux:       "f94dc079d2720bf7d1574ed68460b432071545a977ec7f3619a4ba435f813403"
    sha256 cellar: :any, x86_64_linux:      "7aee847bee7fba4eb38b4a8d8a8b8b2864ffca292776c46243bb30b55cafaa71"
  end

  depends_on "dune" => :build
  depends_on "ocaml" => :build
  depends_on "opam" => :build
  depends_on "ocaml-findlib"
  depends_on "rocq"

  # Only used to provide a version number for `opam install` (build-only ppx)
  resource "ppx_optcomp" do
    url "https://raw.githubusercontent.com/janestreet/ppx_optcomp/refs/tags/v0.17.1/ppx_optcomp.opam"
    sha256 "59af9cf06bdc1d2682de3eb95bd179e48659d4dc76bd60e15feb5fbe07d42400"
  end

  allow_network_access! :build

  def install
    ENV["OPAMROOT"] = buildpath/".opam"
    ENV["OPAMYES"] = "1"
    system "opam", "init", "--compiler=ocaml-system", "--disable-sandboxing", "--no-setup"
    ppx_optcomp_version = resource("ppx_optcomp").version
    system "opam", "install", "ppx_optcomp.v#{ppx_optcomp_version}", "--no-depexts"

    ENV.prepend_path "OCAMLPATH", buildpath/".opam/ocaml-system/lib"
    ENV.prepend_path "OCAMLPATH", formula_opt_lib("rocq")/"ocaml"
    ENV.prepend_path "OCAMLPATH", formula_opt_lib("ocaml-findlib")/"ocaml"

    system "dune", "build", "-p", name, "@install"
    system "dune", "install", name, "--prefix=#{prefix}",
           "--libdir=#{lib}/ocaml",
           "--docdir=#{doc.parent}"
  end

  test do
    (testpath/"test.v").write <<~ROCQ
      From micromega_plugin Require Import PosDef NatDef formula witness.
    ROCQ
    ENV.prepend_path "OCAMLPATH", opt_lib/"ocaml"
    system formula_opt_bin("rocq")/"rocq", "compile", testpath/"test.v"
  end
end
