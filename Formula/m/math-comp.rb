class MathComp < Formula
  desc "Mathematical Components for the Coq proof assistant"
  homepage "https://math-comp.github.io/math-comp/"
  url "https://github.com/math-comp/math-comp/archive/refs/tags/mathcomp-2.6.0.tar.gz"
  sha256 "b2e8c5c93fdc9bb5ed9b8a06d1c028aa0096a45b1f3ac6c6509d7a6500c72253"
  license "CECILL-B"
  revision 9
  head "https://github.com/math-comp/math-comp.git", branch: "master"

  bottle do
    manifest_sha256 "7cc190999593db12c506bddfa1414c3697b8211127238387c7362d528dad2099"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "99438d8b96494381028b8dc07501e7170f37762866249be54bf86e2802822476"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f0a34651cdce44e3dcce8ce2a168f5bdd19f7234f842413d29a3af5e191d92d1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3f3db1f88a869c9c5e97b32cc97a0e439928775c940e3ec2547c69161fad08e9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ec031826caa91ecbb3d56b206cacdda763be943f8790573b991169bf12c613bf"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "82cca4bb9f0e8ed65bf2e4ba7fb204c5f854daac2923f21f1b51faae5494f4c8"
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
