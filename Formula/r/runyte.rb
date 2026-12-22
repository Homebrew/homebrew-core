class Runyte < Formula
  desc "Terminal workspace built around a modal text editor"
  homepage "https://runyte.com"
  url "https://github.com/runyte/runyte/archive/refs/tags/v0.6.0.tar.gz"
  sha256 "b24e8b413ee80c318339b0870235921684d06aae0e9f6b7684708359c8076829"
  license "MPL-2.0"

  bottle do
    manifest_sha256 "5a8e95995342e5da3cb852ca9b71dd717fd81e9b91388725c68e220b0527c669"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "43ddc99019cfc12c91a53900f157c28f49c9d34f13377f95ca0c639e2c3d1d90"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8e9456b8d26952014fe050ec9519d75a9ef006dee3512ce3062d3373c93bd21b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "65aa3343e01b0303bea69afc8dcf7ac73df61b573e03fdaf17ebc4ee18961113"
    sha256 cellar: :any,                 arm64_linux:       "49dc405bb93b757d0de5706ff0463f6230b5235f41b00dd7bb57477f2294c15c"
    sha256 cellar: :any,                 x86_64_linux:      "43e93afdaa5f8c4efb4b8375695497e880c28d16b9dafb7261c8645e322376a5"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  uses_from_macos "sqlite", since: :tahoe # requires sqlite3_set_clientdata

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBSQLITE3_SYS_USE_PKG_CONFIG"] = "1"
    system "cargo", "install", *std_cargo_args
    bin.install_symlink "runyte" => "runed"
  end

  test do
    (testpath/"test.yaml").write <<-EOS
      random
    EOS
    assert_match "Error: invalid YAML", shell_output("#{bin}/runyte --editor --config test.yaml 2>&1", 1)
  end
end
