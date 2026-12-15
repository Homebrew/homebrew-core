class HierarchyBuilder < Formula
  desc "High level commands to declare a hierarchy based on packed classes"
  homepage "https://github.com/math-comp/hierarchy-builder"
  url "https://github.com/math-comp/hierarchy-builder/releases/download/v1.10.4/hierarchy-builder-1.10.4.tar.gz"
  sha256 "3c2aef7e13c548190c4a36d2e155dcaa3bd82acb9fe8c99ca98210d76484bc3d"
  license "MIT"
  revision 1
  compatibility_version 3

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "0374052fa9495ce59626105f6db4eb790a8f8de8568534857260462e07d3b45d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "69efdcc22c875f7f9234c7a79491c705018e83b6f3cf28e79af93ca119a768a3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4464bba3c6020b06f2eb340a2fa7cfc73c019f253dd5a1ecd1dbdf7e0502050c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "801af809d37c3ea190060f2375e07353808ba0beb14a73bd0c3bd40ada48bee4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f03497050d7aa6a2ca009c3605db5d5b7b369415a71acac44dc795f63e1f8790"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "2111086f60aafe5a6cd6ed648f25874c3d9b51f69f603f1290eabf98bc78c3ff"
  end

  depends_on "rocq"
  depends_on "rocq-elpi"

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
