class Iproute2mac < Formula
  include Language::Python::Shebang

  desc "CLI wrapper for basic network utilities on macOS - ip command"
  homepage "https://github.com/brona/iproute2mac"
  url "https://github.com/brona/iproute2mac/releases/download/v1.8.0/iproute2mac-1.8.0.tar.gz"
  sha256 "663e08f067582a56f36c2fbff9a66692b7f3e9578d6f41f11d0d40152aae7fd3"
  license "MIT"

  bottle do
    manifest_sha256 "bdb3a47a0b1301e7a4fa8058b07b196a99d6288c049a445d2dc33a8d61fa3114"
    sha256 cellar: :any_skip_relocation, all: "8c19418d402bcd542c3e75fd010b0a676fb7d93264c51922552603847cf078c9"
  end

  depends_on :macos
  depends_on "python@3.15"

  deny_network_access!

  def install
    libexec.install "src/iproute2mac.py"
    libexec.install "src/ip.py" => "ip"
    libexec.install "src/bridge.py" => "bridge"
    libexec.install "src/ss.py" => "ss"
    libexec.install "src/tc.py" => "tc"
    rewrite_shebang detected_python_shebang,
                    libexec/"ip",
                    libexec/"bridge",
                    libexec/"iproute2mac.py",
                    libexec/"ss",
                    libexec/"tc"
    bin.write_exec_script (libexec/"ip"),
                          (libexec/"bridge"),
                          (libexec/"ss"),
                          (libexec/"tc")
  end

  test do
    system "/sbin/ifconfig -v -a 2>/dev/null"
    system bin/"ip", "route"
    system bin/"ip", "address"
    system bin/"ip", "neigh"
    system bin/"bridge", "link"
    system bin/"ss"
    system bin/"tc", "qdisc", "show"
  end
end
