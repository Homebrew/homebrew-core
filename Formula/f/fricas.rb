class Fricas < Formula
  desc "Advanced computer algebra system"
  homepage "https://fricas.github.io"
  url "https://github.com/fricas/fricas/releases/download/1.4.0/fricas-1.4.0-full.tar.bz2"
  sha256 "e113c721aaba673226d0806076a12ec82c07562c2954479443047d4264172514"
  license "BSD-3-Clause"
  revision 3

  bottle do
    manifest_sha256 "e51c39e57d90c56752b7bccd7c2981824a3d05c72baa3d7b4840168eb0a92fad"
    sha256 cellar: :any, arm64_golden_gate: "5eb94167ee0575a8d12f530ca7810103095872fab75a12ba88ccce1641ee68cf"
    sha256 cellar: :any, arm64_tahoe:       "ecdceef3168fc6bbb03d9a8bc112738b4d86ab1b6c361e5c6208f505dbeaa68d"
    sha256 cellar: :any, arm64_sequoia:     "31db579155682153da5694322d0180a34bbfed3d4322f8125561770c4e0970d3"
    sha256 cellar: :any, arm64_linux:       "2cda881b6d8bcea0f7029d96e7472065be1491cf5871a0935bd20626e6be49da"
    sha256 cellar: :any, x86_64_linux:      "6716109280276ce62d16e793c941c6eb3883850e2250765e0a32a0948e7a47d3"
  end

  depends_on "gmp"
  depends_on "libice"
  depends_on "libsm"
  depends_on "libx11"
  depends_on "libxau"
  depends_on "libxdmcp"
  depends_on "libxpm"
  depends_on "libxt"
  depends_on "sbcl"
  depends_on "zstd"

  deny_network_access!

  def install
    args = %w[
      --with-lisp=sbcl
      --enable-lisp-core
      --enable-gmp
    ]

    mkdir "build" do
      system "../configure", *std_configure_args, *args
      system "make"
      system "make", "install"
    end
  end

  test do
    assert_match %r{ \(/ \(pi\) 2\)\n},
      pipe_output("#{bin}/fricas -nosman", "integrate(sqrt(1-x^2),x=-1..1)::InputForm")
  end
end
