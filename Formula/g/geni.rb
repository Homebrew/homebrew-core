class Geni < Formula
  desc "Standalone database migration tool"
  homepage "https://github.com/emilpriver/geni"
  url "https://github.com/emilpriver/geni/archive/refs/tags/v1.3.4.tar.gz"
  sha256 "2a57169850dded856604ff39f58e935b8678cc59b4d29be116a53557dc040d4a"
  license "MIT"

  bottle do
    manifest_sha256 "1c89accf4af8e4ff085a43f3173cf835d871ed1519dd88f4b13d2e44edf7db3c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f85de71d95f1e2196dd5ff7a9aa8112e6fdeb7ab772e43d8f582225330d2eff5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2e898ce6d76bbaed220dadc127b92eff4c3126248945cafd4aebbc4fb300fd85"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "22471864ad6f91e46e18242dbc9656cb9bd850a42b9ddc1fb3244f91880216d9"
    sha256 cellar: :any,                 arm64_linux:       "f4a8b10ef011dd62fd754be9e7e120658f5e148f3c148227e00031b8292b8b71"
    sha256 cellar: :any,                 x86_64_linux:      "d8190253211cbb35a9138c8aca8f2c3120e6a4639d7af89c6b479b36a3e741cc"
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
    ENV["DATABASE_URL"] = "sqlite3://test.sqlite"
    system bin/"geni", "create"
    assert_path_exists testpath/"test.sqlite", "failed to create test.sqlite"
    assert_match version.to_s, shell_output("#{bin}/geni --version")
  end
end
