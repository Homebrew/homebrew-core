class Runyte < Formula
  desc "Terminal workspace built around a modal text editor"
  homepage "https://runyte.com"
  url "https://github.com/runyte/runyte/archive/refs/tags/v0.5.0.tar.gz"
  sha256 "f5cefeb992f6ec144288d91c1b587435db917124c5d3679d888d975a14f4474a"
  license "MPL-2.0"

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
