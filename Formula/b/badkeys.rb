class Badkeys < Formula
  include Language::Python::Virtualenv

  desc "Tool to find common vulnerabilities in cryptographic public keys"
  homepage "https://badkeys.info"
  url "https://files.pythonhosted.org/packages/88/05/20473adb8dddf078263f44d9763abea75dfe205cdacacb8331bbe6122223/badkeys-0.0.24.tar.gz"
  sha256 "f70301a9cfab14dac77531f69b588027335696db569dbcb2b69eea1173dde65b"
  license "MIT"
  head "https://github.com/badkeys/badkeys.git", branch: "main"

  bottle do
    manifest_sha256 "8ceae200245bbfb470dc95b34a0c9339c1e927f21d9a60c5bda122cbbc7631e0"
    sha256 cellar: :any, arm64_golden_gate: "910d660a25c605eced5f6416148e3ec94b5b4e0fa885e265c3a36301c1a785b6"
    sha256 cellar: :any, arm64_tahoe:       "c8018e1bc0a298cc8ea6ed10f07503079686b1a8e4f47a99ecb2baf8027c77a0"
    sha256 cellar: :any, arm64_sequoia:     "7b6c7604300f8010430c938fa34cb8cf88d7b9054362c25e894227ba8ed28df3"
    sha256 cellar: :any, arm64_linux:       "9d2eb6bdb71a565ad11903ef1da9c92651cd127744a4f4dcaf4c6d38f0169bd8"
    sha256 cellar: :any, x86_64_linux:      "4f56e7a8e3c45b164efd9fd4e86657655b512e7891682af2598e722de26b2dfd"
  end

  depends_on "cryptography" => :no_linkage
  depends_on "gmp"
  depends_on "libmpc"
  depends_on "mpfr"
  depends_on "python@3.15"

  pypi_packages exclude_packages: "cryptography"

  resource "gmpy2" do
    url "https://files.pythonhosted.org/packages/0b/3d/1c648af871024438207d5a017fb3f0ebc6da6b59bb9ff6f5047464a3192d/gmpy2-2.3.2.tar.gz"
    sha256 "f20b7e2f8fd16f8d6846bb5b73359c3cc5aa41ec5cf266321d362f547c8fd097"
  end

  resource "pyopenssl" do
    url "https://files.pythonhosted.org/packages/ae/f8/288355ae9e0b7e21b600807009cc3494bc90234c643b75c400ec51e9060a/pyopenssl-26.5.1.tar.gz"
    sha256 "390635a570ced549027a8cad18315b2a08c6c6fa06a71d6ad0cd3bb40bb1fcaa"
  end

  allow_network_access! [:build, :test]

  def install
    virtualenv_install_with_resources
  end

  test do
    output = shell_output("#{bin}/badkeys --update-bl")
    assert_match "Writing new badkeysdata.json...", output

    # taken from https://raw.githubusercontent.com/badkeys/badkeys/main/tests/data/rsa-debianweak.key
    (testpath/"rsa-debianweak.key").write <<~EOS
      -----BEGIN RSA PUBLIC KEY-----
      MIIBCgKCAQEAwJZTDExKND/DiP+LbhTIi2F0hZZt0PdX897LLwPf3+b1GOCUj1OH
      BZvVqhJPJtOPE53W68I0NgVhaJdY6bFOA/cUUIFnN0y/ZOJOJsPNle1aXQTjxAS+
      FXu4CQ6a2pzcU+9+gGwed7XxAkIVCiTprfmRCI2vIKdb61S8kf5D3YdVRH/Tq977
      nxyYeosEGYJFBOIT+N0mqca37S8hA9hCJyD3p0AM40dD5M5ARAxpAT7+oqOXkPzf
      zLtCTaHYJK3+WAce121Br4NuQJPqYPVxniUPohT4YxFTqB7vwX2C4/gZ2ldpHtlg
      JVAHT96nOsnlz+EPa5GtwxtALD43CwOlWQIDAQAB
      -----END RSA PUBLIC KEY-----
    EOS

    output = shell_output("#{bin}/badkeys #{testpath}/rsa-debianweak.key", 4)
    assert_match "blocklist/debianssl vulnerability, rsa[2048], #{testpath}/rsa-debianweak.key", output
  end
end
