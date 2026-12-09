class Gixy < Formula
  include Language::Python::Virtualenv

  desc "NGINX configuration static analyzer focused on security"
  homepage "https://gixy.getpagespeed.com/"
  url "https://files.pythonhosted.org/packages/b8/3a/e216b5d034fdd8ad8ac27e94734fb1864501056e2e9d316acc971d0f2a44/gixy_ng-0.2.66.tar.gz"
  sha256 "dc265c7967f3114882d3e4f725d81d0b86cd7ec0659b0a375061d08ae054a7ca"
  license "MPL-2.0"

  bottle do
    manifest_sha256 "5671597d0ef5b2b4e16b03bb0acaf450894e0f51360b71360b482df9edd5f5fa"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e4efbb7efed56d4c5e7e526e6cb0c6d7831566d60d1e4ddb4d72cfea2e35b8a4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "19b98c6df6af08fe5c641194a4216a514f43130e90a54040a8aec315b31d4479"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fb3c4bd69191a0aa8207f4988c1e70f2d9c634d8b2e21fe06ecde579d173703c"
    sha256 cellar: :any,                 arm64_linux:       "7b207f17a19f9474748c3b79c536a4ffabbe736a247c4d9c33bdeac28417a5e8"
    sha256 cellar: :any,                 x86_64_linux:      "17e59130648c8f25085b88220d3e4aeec9d46365b0424b7c2cd377a2cca78a78"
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
