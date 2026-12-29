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
    manifest_sha256 "801a92ca29084c63b830bf137fe84a064e8df00004b00e5aad41b9032c7d4d0b"
    sha256 arm64_golden_gate: "38180a53ffe7e4be712db068f4a9461c3cc4a4b16edccafbbe589d55e624143e"
    sha256 arm64_tahoe:       "81327a6bac010d64159b357a7607b30d045457c7322f8658dd9c8212beaf0d1c"
    sha256 arm64_sequoia:     "fd403d0ee6ee908710e1d5f559ae6adae53124e30a16e58d554fb13cf9dedc4c"
    sha256 x86_64_linux:      "c29286af59fd02784fdc8acf6ab28e618de3b712567fe7e8d8b827b66bb37841"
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
