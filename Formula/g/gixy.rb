class Gixy < Formula
  include Language::Python::Virtualenv

  desc "NGINX configuration static analyzer focused on security"
  homepage "https://gixy.getpagespeed.com/"
  url "https://files.pythonhosted.org/packages/97/5c/a736f0c167fde94217a177078aa8e15abe5bd568b950b75e659cb37f3e08/gixy_ng-0.2.71.tar.gz"
  sha256 "66ef691f6af31b3d041aeba3817940c52faabfcb9eef186519a216ec3263ed4d"
  license "MPL-2.0"

  bottle do
    manifest_sha256 "77880c03b2f0db69453363834ec642fdee26a992fb0e1f16dc27eab0374cb57e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "edd7a532deca6de737f118d2924c581e35b9adb6aeaa56aa628ed2db87698d1d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "98aa0ea4e1cb6c2e7e52d54284e4fc8df3740c705d3569b4ae081f2290e0efa8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "78f01576ab652c83dece36511de1125af68b6f9b0e0cce9676a2d9eb9c22a86d"
    sha256 cellar: :any,                 arm64_linux:       "365322467150107c963c8e92fef04bde9e30b6bcb16339fea4a62aef03cb9353"
    sha256 cellar: :any,                 x86_64_linux:      "20fa3c693015e9801d00093d3fa6fbd5d86c6094cf63f8d04b7469933609939d"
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
