class Cx < Formula
  desc "CLI for querying and managing Coralogix observability data"
  homepage "https://github.com/coralogix/cx-cli"
  url "https://github.com/coralogix/cx-cli/archive/refs/tags/v0.1.39.tar.gz"
  sha256 "ed6f27369a15ca5e876c65d0a96049df3928bf86e5c3dd80797b929e26759bac"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "61298e72fac1b70b4264331d0d9e13b5b4eeb7fa954de66eb0de5674e32eca9e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1c1ff144a3c26cc74c03dfeb7206090e0e2294abbff9ffef064879bf3767a3cb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0db588cb60c3b35fdb33301aa09be3ec282b18e436cf15b2e0d42906e08687f6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "72f80c022a22e1872c963827294994ce6d26a1ce336e5a061c6dfbfc8e66595b"
    sha256 cellar: :any,                 arm64_linux:       "f1dc50f19f6aa031dd59b2d6665bb451b9b4e70b50304ca7da8ed3b01f5f370a"
    sha256 cellar: :any,                 x86_64_linux:      "cb6661503561ade4086e88e3bde44a225db0f2e1886c38c8671ae13aca45a033"
  end

  depends_on "rust" => :build

  on_linux do
    depends_on "pkgconf" => :build
    depends_on "dbus"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    ENV["CX_NO_UPDATE_NOTIFIER"] = "1"
    assert_match version.to_s, shell_output("#{bin}/cx --version")

    schema = JSON.parse(shell_output("#{bin}/cx schema"))
    assert_equal "cx", schema["name"]
  end
end
