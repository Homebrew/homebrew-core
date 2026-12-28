class Mktxp < Formula
  include Language::Python::Virtualenv

  desc "Prometheus Exporter for Mikrotik RouterOS devices"
  homepage "https://github.com/akpw/mktxp"
  url "https://files.pythonhosted.org/packages/71/0e/391f243be2553d2ac5f14c455d316a888b74590e77ea3329d86c8b1bd314/mktxp-2.2.0.tar.gz"
  sha256 "71b8d9a6f7c8c1ec977590bfb6fff54a65aaf6ef8f3569a8d83c8e30455f877d"
  license "GPL-2.0-or-later"

  bottle do
    manifest_sha256 "39c72d7419058a0a018a9de516948b7795fda9a6c6a86d54cc5c85d119791e8d"
    sha256 cellar: :any, arm64_golden_gate: "418a4dae1b11393d96e52751cfdcea0a7b868c31b6e5b10990d2a7c0024e4903"
    sha256 cellar: :any, arm64_tahoe:       "b0732662b148957d72d4b5fafabd6577fa9a37f7bb78b1494484046a4bc081c6"
    sha256 cellar: :any, arm64_sequoia:     "6d4a908effdf03cc245af8a6165b6133c6fca8de382035389745df230c4ec820"
    sha256 cellar: :any, arm64_linux:       "99c038d5f685b62d8fbec480de1d4b6ab6dfa8fd2e92460ac63b967ae6143a37"
    sha256 cellar: :any, x86_64_linux:      "aff4c866d57f05b5874a05f26eacea889904f1fec0388acd69ea7e4722f9fd1c"
  end

  depends_on "libyaml"
  depends_on "python@3.15"

  resource "configobj" do
    url "https://files.pythonhosted.org/packages/f5/c4/c7f9e41bc2e5f8eeae4a08a01c91b2aea3dfab40a3e14b25e87e7db8d501/configobj-5.0.9.tar.gz"
    sha256 "03c881bbf23aa07bccf1b837005975993c4ab4427ba57f959afdd9d1a2386848"
  end

  resource "humanize" do
    url "https://files.pythonhosted.org/packages/d0/a7/5391f6db94bf16289ca63ce2632eef2eba7b9991e701016ac66f04539d47/humanize-4.17.0.tar.gz"
    sha256 "1d6a36c453dbfbb3f0b34601d2e0b4ce5d48d780305cd45714843f0068fde6ac"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "prometheus-client" do
    url "https://files.pythonhosted.org/packages/1d/30/09679b96a81c4a2e908013d5a55fbbcfa053879bc7d921a79242a1fcefa0/prometheus_client-0.27.0.tar.gz"
    sha256 "31d444c2b0ede36066a749b48b81cd7ef7f9243a0b3a8a13834f1dd51ffb78d0"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/e8/84/61687654a726c5a28b92f74c70745ee9bf769167e0222135399fe183abbe/pyyaml-6.0.5.tar.gz"
    sha256 "0a4ff1cc504d5eb9d6b29df2b701379809d9a98a6d30c09a0ae135feb9b3b5f4"
  end

  resource "routeros-api" do
    url "https://files.pythonhosted.org/packages/3b/3d/414cfbdc91ca6cf127cde120178ec0961caec4b1810e654f2d4520a475b7/routeros_api-0.21.0.tar.gz"
    sha256 "0d37452a4ff85cd476dca392068d7d76ba430c9b055c39d8dabc5930a997d82d"
  end

  resource "speedtest-cli" do
    url "https://files.pythonhosted.org/packages/85/d2/32c8a30768b788d319f94cde3a77e0ccc1812dca464ad8062d3c4d703e06/speedtest-cli-2.1.3.tar.gz"
    sha256 "5e2773233cedb5fa3d8120eb7f97bcc4974b5221b254d33ff16e2f1d413d90f0"
  end

  resource "texttable" do
    url "https://files.pythonhosted.org/packages/ba/5a/14653a5a28c66a984bce5bdceae61543b92c8d656e85b073ce3d38f6ee5f/texttable-1.7.5.tar.gz"
    sha256 "e6f02c0b32912b8537f64a7e12cf49cd6c32b98751e952f49f842260d0792ed9"
  end

  resource "waitress" do
    url "https://files.pythonhosted.org/packages/bf/cb/04ddb054f45faa306a230769e868c28b8065ea196891f09004ebace5b184/waitress-3.0.2.tar.gz"
    sha256 "682aaaf2af0c44ada4abfb70ded36393f0e307f4ab9456a215ce0020baefc31f"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mktxp info")

    assert_match "Sample-Router", shell_output("#{bin}/mktxp --cfg-dir #{testpath} show")
  end
end
