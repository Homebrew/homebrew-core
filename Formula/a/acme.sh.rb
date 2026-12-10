class AcmeSh < Formula
  desc "ACME client"
  homepage "https://github.com/acmesh-official/acme.sh"
  url "https://github.com/acmesh-official/acme.sh/archive/refs/tags/3.1.8.tar.gz"
  sha256 "86aaff8ad8b4fd1c93a3fd376d2f7a90640d904fd84ccb28fdb60bdd72a1a3a7"
  license "GPL-3.0-only"

  bottle do
    manifest_sha256 "5ead76427152edbcf837cc7e76f3eb2818a15732b413fe5670e74a808a569b83"
    sha256 cellar: :any_skip_relocation, all: "aead95c71dfadd1a354733878304968a5d58709027dba9c8147a76e8537ae3ff"
  end

  deny_network_access!

  def install
    libexec.install [
      "acme.sh",
      "deploy",
      "dnsapi",
      "notify",
    ]

    bin.install_symlink libexec/"acme.sh"
    bash_completion.install "acme.sh.completion" => "acme.sh"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/acme.sh --version")

    expected = /Main_Domain\s*KeyLength\s*SAN_Domains\s*Profile\s*CA\s*Created\s*Renew/i
    assert_match expected, shell_output("#{bin}/acme.sh --list")
  end
end
