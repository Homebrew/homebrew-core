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
    manifest_sha256 "27ddfdfc1e31f848ba55349cf9dd03351e684f7d8e821f0aab9fe1f17686d9f8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "285b30899111f8d93e2162456d6c5797517c7377217a414edfea443ad61aca81"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cc3deb739e6e1999d3f16890a9a877ceb5ba0912b58bbf06e6c0660214e03b12"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f60b282c726137009bd368f9a31c5a55ffd3653e7856c3b7392687f9fc7599c7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7df510e2fa2a91c506a22f007ab69b1d49ed32f9ed804655835153d9c35558ba"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "fcfcec0e3f36d180ebd374931a1a255a03f91a817724d1d704dd11d78dfa8865"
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
