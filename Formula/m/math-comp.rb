class MathComp < Formula
  desc "Mathematical Components for the Coq proof assistant"
  homepage "https://math-comp.github.io/math-comp/"
  url "https://github.com/math-comp/math-comp/archive/refs/tags/mathcomp-2.6.0.tar.gz"
  sha256 "b2e8c5c93fdc9bb5ed9b8a06d1c028aa0096a45b1f3ac6c6509d7a6500c72253"
  license "CECILL-B"
  revision 7
  head "https://github.com/math-comp/math-comp.git", branch: "master"

  bottle do
    manifest_sha256 "f8146de4265049cc8f91d8111ae84c1a4879042c621df8053f3ab2898e9b9dfc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ce6f458292e23bcd3b7c995f1cbe19e9736b181c383796b8a696ba560b866f8b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6eb62162cfa1da611a4c096d66907dce693e507c3eeabd8657344c2c33855eac"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "83ec33d33129b9a3c43e5b8a173aa57a8fdbf75f0dcc34dc318ee3642dd058ac"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7c6ad31d1d7740821d5d8228e9b2ee8b9c0afb56375e8db6013d77011bccafaf"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "bad082f6010367b85a203ca9112ac2a4f0e8387449a3e2daad721caee6a81159"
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
