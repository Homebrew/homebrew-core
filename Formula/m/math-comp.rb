class MathComp < Formula
  desc "Mathematical Components for the Coq proof assistant"
  homepage "https://math-comp.github.io/math-comp/"
  url "https://github.com/math-comp/math-comp/archive/refs/tags/mathcomp-2.6.0.tar.gz"
  sha256 "b2e8c5c93fdc9bb5ed9b8a06d1c028aa0096a45b1f3ac6c6509d7a6500c72253"
  license "CECILL-B"
  revision 8
  head "https://github.com/math-comp/math-comp.git", branch: "master"

  bottle do
    manifest_sha256 "3fde5f7be21d6eb3d8a6133b5cc21a43bc5e3d2ba45ecee212940425eb473626"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "84d37a978db4c36eb42382681e30eeec08189cfb6b636474d01fee0ebc67fff3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "69a5f971a12a280e1d493e7edf6b460ae77af20c664f03b0e2bc112f8d618526"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "62a5c69ba2ed66177aa6d3052d910f18731b85a0e73e61ab105dd7211a68dd2a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "075b5fbe071bd6a9ee8e4f81f6f8e75d1fb12dd9799d0b56c3314dbaa11ee37f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "2b185d984a1d2b3c6f112f7261cf0bef9f5589725994b0ec1ff92ce5f58a0f9f"
  end

  depends_on "ocaml" => :build
  depends_on "ocaml-findlib" => :build
  depends_on "hierarchy-builder"
  depends_on "rocq"
  depends_on "rocq-elpi"
  depends_on "rocq-micromega-plugin"

  deny_network_access!

  def install
    ENV["OCAMLFIND_CONF"] = formula_opt_libexec("rocq-elpi")/"lib/findlib.conf"
    ENV.prepend_path "OCAMLPATH", formula_opt_lib("rocq-micromega-plugin")/"ocaml"

    system "make"
    system "make", "install", "COQLIBINSTALL=#{lib}/ocaml/coq/user-contrib"
  end

  test do
    (testpath/"testing.v").write <<~ROCQ
      From mathcomp Require Import ssreflect seq.

      Parameter T: Type.
      Theorem test (s1 s2: seq T): size (s1 ++ s2) = size s1 + size s2.
      Proof. by elim : s1 =>//= x s1 ->. Qed.

      Check test.
    ROCQ

    ENV["OCAMLFIND_CONF"] = formula_opt_libexec("rocq-elpi")/"lib/findlib.conf"
    ENV.prepend_path "OCAMLPATH", formula_opt_lib("rocq-micromega-plugin")/"ocaml"
    assert_match(/\Atest\s+: forall/, shell_output("#{formula_opt_bin("rocq")}/rocq compile testing.v"))
  end
end
