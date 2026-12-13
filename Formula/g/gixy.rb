class Gixy < Formula
  include Language::Python::Virtualenv

  desc "NGINX configuration static analyzer focused on security"
  homepage "https://gixy.getpagespeed.com/"
  url "https://files.pythonhosted.org/packages/0a/97/19259691ea464f173bb6121b5ee568bd04dbed823645917ce004ee257220/gixy_ng-0.2.67.tar.gz"
  sha256 "e73eefdb494b63779c4f0e8509a42bee25986fbc3ae70aa636e9ca4edc479b45"
  license "MPL-2.0"

  bottle do
    manifest_sha256 "9f638129ee0cb5a17c89c360e12b945bdc18ed264d6b35998d9d6e119788a3c6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d070c4f3b05d040b4fc46331ce4840702fe90299c3144454938096c03547fe8f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8781b09a2301740530a4d9bf28aa6c9ef55d52903f8b8bb856a64b186df660f3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6001fb829817fc55987eb572bd716af311272808b7e9ef7bad4d87e9d9415295"
    sha256 cellar: :any,                 arm64_linux:       "e6f5fc7bf2f5bc043808fbbf47f043bdb22a3c8374b16e4dd0b3d4b933b99ff0"
    sha256 cellar: :any,                 x86_64_linux:      "69d93f0f010b5092f425b72e5ad01f2de0b2f6c2bf36b310c32d55fbaacace32"
  end

  depends_on "python@3.15"

  resource "configargparse" do
    url "https://files.pythonhosted.org/packages/14/94/269624ec6e8fc8fd5ab6a81c208aea9e02327b8874f9bc254f5379d5a2ec/configargparse-1.10.2.tar.gz"
    sha256 "2deb0b3d6d46ff6e3218fcd350127507c5e3c11e21c8072a9fb24531dfc9bd4a"
  end

  resource "jinja2" do
    url "https://files.pythonhosted.org/packages/df/bf/f7da0350254c0ed7c72f3e33cef02e048281fec7ecec5f032d4aac52226b/jinja2-3.1.6.tar.gz"
    sha256 "0137fb05990d35f1275a587e9aee6d56da821fc83491a0fb838183be43f66d6d"
  end

  resource "markupsafe" do
    url "https://files.pythonhosted.org/packages/38/9b/e422a865e1d5d57d0e509b4e0bf1c1a70a7f6382c29a5aa428df994c8bc8/markupsafe-3.0.4.tar.gz"
    sha256 "2e9ad7dd851bf45fab9f75cbff4cb493fee9979e8d8c7c9c3ee119022518edd6"
  end

  resource "ngxparse" do
    url "https://files.pythonhosted.org/packages/51/ed/f5200aa4f5c022ff149e136ef8bc2e6173c0558d3fd94088a0359c1503c3/ngxparse-0.5.17.tar.gz"
    sha256 "d334e03d004086ff571f8607d0db59ce66ed28316662ef6ed16a4cc35bcf312a"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gixy --version")

    (testpath/"vuln.conf").write <<~NGINX
      http {
        server {
          listen 80;
          location / {
            return 301 http://$host$uri;
          }
        }
      }
    NGINX
    # Gixy exits non-zero when issues are found, hence the trailing `:1`.
    output = shell_output("#{bin}/gixy --format=json #{testpath}/vuln.conf 2>&1", 1)
    assert_match "http_splitting", output
  end
end
