class Gixy < Formula
  include Language::Python::Virtualenv

  desc "NGINX configuration static analyzer focused on security"
  homepage "https://gixy.getpagespeed.com/"
  url "https://files.pythonhosted.org/packages/22/3b/1e6ea68e8a48305587e9e468e5e784d2dcb627ec8146bd912eb2d5f1eca5/gixy_ng-0.2.72.tar.gz"
  sha256 "94be9722c2c500bd84a3a84b1380ae872b9a776d43a6c1507267c25c2e0c0e6c"
  license "MPL-2.0"

  bottle do
    manifest_sha256 "aeff28517b694b3e732366cc502131d61246a3cd9db772c67c40eaac9cb768ed"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f430ca3dbc38a9c8359fadd7a8bf64daf18a1e61a5b537883913601eae8d5221"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1d5f80a45cecd11d575cd4701cb3960e94155882d4f97a9a007f35c5fabd9035"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9dbc7aad03ce3cc7dccaea7f0c6f9b2f061d924917f60eef8171911dba737788"
    sha256 cellar: :any,                 arm64_linux:       "67d32c053556c650914c58210ddabbbb910ce6a6b1178255a898f27fddedf57a"
    sha256 cellar: :any,                 x86_64_linux:      "a12489a301f723a9067902223eca1ee14a43e51ce656f5b6f0610116ba2d1fd0"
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
