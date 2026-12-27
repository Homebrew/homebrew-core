class RocqMicromegaPlugin < Formula
  desc "Micromega decision procedures plugin for the Rocq prover"
  homepage "https://github.com/rocq-community/micromega-plugin"
  url "https://github.com/rocq-community/micromega-plugin/archive/refs/tags/v1.1.2.tar.gz"
  sha256 "329fa0bf74a353deca8c0443b4a143f9072430e2c72e6f2c9136631f1ebe537f"
  license "LGPL-2.1-only"
  revision 1
  compatibility_version 2

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "8228c4828e83775d4e8b468b1c4694b9471b758b4ba70c0a1468bcd9c7bb27c0"
    sha256 cellar: :any, arm64_golden_gate: "cd0cea43153097a3d2ffbae81f70d85124a815f5aa0ec8ee7454ec6d682795f8"
    sha256 cellar: :any, arm64_tahoe:       "a418b9dc7438fa29c094b9b994d6ec46b486081b682bc8d0b0b9f66aab468b3c"
    sha256 cellar: :any, arm64_sequoia:     "f7e3458f0d2da3ea635438ce5b1f7f7e022da67a188740f0b82da172233858f6"
    sha256 cellar: :any, arm64_linux:       "d55bffc6549ba35878938eb98297ee1ec105df1fc19b2a54d2e6d0eff25f31ee"
    sha256 cellar: :any, x86_64_linux:      "6cd70a728165919ca7a746093a181c93c2f849b0b5021e9d2fbc7a937f3202c4"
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
