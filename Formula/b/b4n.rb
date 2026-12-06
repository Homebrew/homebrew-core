class B4n < Formula
  desc "Terminal user interface (TUI) for Kubernetes API written in Rust"
  homepage "https://github.com/fioletoven/b4n"
  url "https://github.com/fioletoven/b4n/archive/refs/tags/v1.5.0.tar.gz"
  sha256 "086c7a19fa7940bf0bf1fe085a9dbec71d61cd0c995ebbc47f25e8a4e05c15b5"
  license "MIT"
  head "https://github.com/fioletoven/b4n.git", branch: "main"

  bottle do
    manifest_sha256 "74d662ebfe528ae4692e19f8d449efeddbb5f5ba75b72c82429f785a29cb475e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a462fcde7f6592266a7039adc2141a3a070a5bc049b7368ef0670fec9ccfddf4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dd845937b03e3500682a1e04d72670396709547e6e83109a6e861dff8d4b27d1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0500b4021d42de02594189cd829e589fccc9b89e7c6f543513b13c6098a8c4ee"
    sha256 cellar: :any,                 arm64_linux:       "441f7b5844c4e3ab94a105e23076adea33c21bb884838bff448ab728ace3e2bd"
    sha256 cellar: :any,                 x86_64_linux:      "600655ad6a830f16d49d6763d66071b3e4d67212ff80cf41320009c915118d2b"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    # a cli will complain on incorrectly configured kube context or config file passed
    assert_match "Error: Kube context 'none' not found in configuration.",
                 shell_output("#{bin}/b4n --kube-config=/dev/null --context=none 2>&1", 1)
  end
end
