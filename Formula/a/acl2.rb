class Acl2 < Formula
  desc "Logic and programming language in which you can model computer systems"
  homepage "https://www.cs.utexas.edu/~moore/acl2/"
  url "https://github.com/acl2/acl2/archive/refs/tags/8.7.tar.gz"
  sha256 "d6013c22e190cbd702870d296b5370a068c14625bf7f9d305d2d87292b594d52"
  license "BSD-3-Clause"
  revision 10

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "613cc169a22c40b89c322ae66330d10ffaff328cd3a48923968ec65222c0472b"
    sha256 arm64_golden_gate: "c6b47a9f951fa8d549621876e6f36346e83ec756858409dc1d5bfdbec85e752e"
    sha256 arm64_tahoe:       "26ac29e7e48e17b5a13235511ab588f3ceab8ed40ee577c5e01f3a10ab1ac005"
    sha256 arm64_sequoia:     "7c1b33f7f5c59b5bc8c9fb6aec7be721001ff12ca97eefe577633f54016cd3ba"
    sha256 x86_64_linux:      "b2d4c6eefe343417bcbb6fef7195beab4173ff6778bb1e06fe67a27dd0fd8876"
  end

  depends_on "sbcl"

  on_linux do
    # ACL2 rejects a Lisp that doesn't error on floating-point overflow
    depends_on arch: :x86_64
  end

  deny_network_access!

  def install
    # Remove prebuilt binaries
    rm_r buildpath.glob("books/kestrel/axe/*/{examples,tests}")

    # Move files and then build to avoid saving build directory in files
    libexec.install Dir["*"]

    sbcl = Formula["sbcl"]
    args = ["LISP=#{sbcl.opt_bin}/sbcl", "USE_QUICKLISP=0", "ACL2_MAKE_LOG=NONE"]
    system "make", "-C", libexec, "all", "basic", *args
    system "make", "-C", libexec, "all", "basic", *args, "ACL2_PAR=p"

    ["acl2", "acl2p"].each do |acl2|
      inreplace libexec/"saved_#{acl2}", sbcl.prefix.realpath, sbcl.opt_prefix
      (bin/acl2).write_env_script libexec/"saved_#{acl2}", ACL2_SYSTEM_BOOKS: "#{libexec}/books"
    end
  end

  test do
    output = pipe_output(bin/"acl2", "(+ 2 2)", 0)
    assert_match "ACL2 !>4\nACL2 !>Bye.", output.strip
  end
end
