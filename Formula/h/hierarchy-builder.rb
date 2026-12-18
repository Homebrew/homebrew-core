class HierarchyBuilder < Formula
  desc "High level commands to declare a hierarchy based on packed classes"
  homepage "https://github.com/math-comp/hierarchy-builder"
  url "https://github.com/math-comp/hierarchy-builder/releases/download/v1.10.4/hierarchy-builder-1.10.4.tar.gz"
  sha256 "3c2aef7e13c548190c4a36d2e155dcaa3bd82acb9fe8c99ca98210d76484bc3d"
  license "MIT"
  revision 2
  compatibility_version 3

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "c50788da1f446dfadc60f630b52c887d63294b2ccbe4ffc1a0dc25cb34f003b2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8a854b43fd26af2de540fe0a83b0ffe1b180042663580bb4d8e43da414a46a64"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a7268bb17e488e61fb1c66ecf6f57d0f818b9fba5b59246dba74170bd2922615"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f0ee61b33631c9a53297c6594db8656a01ac8509f15c5e362970c8e3f9d0fd9c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "733caf65c462fc6065c0d4f2d915a8b60b60adec1345acc4f45045313ed8ec72"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "1f2ea24ff57068cf1db6832af60fb0df43e84d0d28eecf3c715ce79987f082b7"
  end

  depends_on "rocq"
  depends_on "rocq-elpi"

  deny_network_access!

  def install
    ENV["OCAMLFIND_CONF"] = formula_opt_libexec("rocq-elpi")/"lib/findlib.conf"
    system "make", "build"
    system "make", "install", "COQLIB=#{lib}/ocaml/coq"
  end

  test do
    (testpath/"test.v").write <<~ROCQ
      From HB Require Import structures.
      From Stdlib Require Import ssreflect ZArith.

      HB.mixin Record IsAddComoid A := {
        zero : A;
        add : A -> A -> A;
        addrA : forall x y z, add x (add y z) = add (add x y) z;
        addrC : forall x y, add x y = add y x;
        add0r : forall x, add zero x = x;
      }.

      HB.structure Definition AddComoid := { A of IsAddComoid A }.

      Notation "0" := zero.
      Infix "+" := add.

      Check forall (M : AddComoid.type) (x : M), x + x = 0.
    ROCQ

    ENV["OCAMLFIND_CONF"] = formula_opt_libexec("rocq-elpi")/"lib/findlib.conf"
    assert_equal <<~ROCQ, shell_output("#{formula_opt_bin("rocq")}/rocq compile test.v")
      forall (M : AddComoid.type) (x : M), x + x = 0
           : Prop
    ROCQ
  end
end
