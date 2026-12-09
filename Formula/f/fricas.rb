class Fricas < Formula
  desc "Advanced computer algebra system"
  homepage "https://fricas.github.io"
  url "https://github.com/fricas/fricas/releases/download/1.4.0/fricas-1.4.0-full.tar.bz2"
  sha256 "e113c721aaba673226d0806076a12ec82c07562c2954479443047d4264172514"
  license "BSD-3-Clause"
  revision 2

  bottle do
    manifest_sha256 "1346de6839d6aa39ef93eadcb8a004e5c467befe3a861d784fa989304803610b"
    sha256 cellar: :any, arm64_golden_gate: "3190bd494c72564670997fb5e8dbcc3a45b52ed3703784281320e8d7ece637e6"
    sha256 cellar: :any, arm64_tahoe:       "1ee180fd59d71d3e580ff9c68e0a05c43b7aaaf72b89fd66c52a53b3a18c2088"
    sha256 cellar: :any, arm64_sequoia:     "e5c2e0224d9cbb1a7262ab3ccf67b4596e85b2bec6cf7bbe1a79e826a14fcf6c"
    sha256 cellar: :any, arm64_linux:       "14b68ae072a6d578b24ea0b089a8767af725e43c9eeafaa42cf108d4f753c65a"
    sha256 cellar: :any, x86_64_linux:      "712f6c222ba2096e94e153a3d99b7c5e4435180b0352e1084e6adb47bb39bf81"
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
