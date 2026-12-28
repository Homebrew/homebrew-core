class Rolldice < Formula
  desc "Rolls an amount of virtual dice"
  homepage "https://github.com/sstrickl/rolldice"
  url "https://github.com/sstrickl/rolldice/archive/refs/tags/v1.16.tar.gz"
  sha256 "8bc82b26c418453ef0fe79b43a094641e7a76dae406032423a2f0fb270930775"
  license "GPL-2.0-only"

  bottle do
    rebuild 1
    manifest_sha256 "e708b1581e524f3474002a2716bc577c2f79fdc64ab985f3ba629ad03fe1eb8c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "17bad19248ee5c8593e2e2edb0c770c100003f94b2a286e6f19680714c965afc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "09a28787c7477eadf288aa7a5ae71453ad26dd4625bb10f16fc018268a30d3ab"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "031af343a052cfcf699f759e5437a87deb519e69a4a5e6eefb321b9e2e1076bf"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:      "1d08c666a00ef58322bc11b9082b063330b818186a6f6fb06ef65e92b599ed96"
    sha256 cellar: :any_skip_relocation, sonoma:            "9d31227c05f614fa803c1de1beba50ad7eafa06ac6f32afd8cf84af2798e778c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ebac82e928ab9231e039a3081c30662038cb584b9f3fb8bbca4c6eaa380440c5"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "92a41852d00239f7c3874e32f8cf7da6f8053a9ae0ddd906dd6e1f2c5da4176f"
  end

  uses_from_macos "libedit" # readline's license is incompatible with GPL-2.0-only

  # Submitted upstream; remove if merged and included in a tagged release
  patch do
    url "https://github.com/sstrickl/rolldice/commit/5e53bade81d0fc972857889c1b690dcd830b439b.patch?full_index=1"
    sha256 "133214dcc8c8d8e4620205273c6c932cc0674e11717bf4b2fa432a205e825cc5"
    type :unofficial
    resolves "https://github.com/sstrickl/rolldice/pull/25"
  end

  deny_network_access!

  def install
    unless OS.mac?
      ENV.append_to_cflags "-I#{formula_opt_libexec("libedit")}/include"
      ENV.append "LDFLAGS", "-L#{formula_opt_libexec("libedit")}/lib"
    end

    system "make", "CC=#{ENV.cc}"
    bin.install "rolldice"
    man6.install Utils::Gzip.compress("rolldice.6")
  end

  test do
    assert_match "Roll #1", shell_output("#{bin}/rolldice -s 1x2d6")
  end
end
