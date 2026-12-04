class ProtonPassCli < Formula
  desc "Command-line interface for Proton Pass"
  homepage "https://protonpass.github.io/pass-cli/"
  url "https://github.com/protonpass/pass-cli/archive/refs/tags/2.8.1.tar.gz"
  sha256 "9bceade49998684a89a8464f65272d764a81845923631dc5b63e5056b8d1d50d"
  license "GPL-3.0-or-later"

  bottle do
    manifest_sha256 "cb0048d6c915004a755f2a9f9a452ddc490b746c9d78d2c01d0226a358034ed2"
    sha256 cellar: :any, arm64_golden_gate: "f534ca2d7c6262334695f8e406b7f05a2190be6093de183813b35bee66a9b019"
    sha256 cellar: :any, arm64_tahoe:       "541001912a14537bd481894d9c3986f64922465e06438fceadb6358c19b8a400"
    sha256 cellar: :any, arm64_sequoia:     "5da8ec892582136acb6f7f7e026fb602f0af95a2d0b8ef27ebc30852223b0162"
    sha256 cellar: :any, arm64_linux:       "3e5abca7f5235658ca2c7c6195aaa516d57825bf5c629051c16cd21ae3c3d69c"
    sha256 cellar: :any, x86_64_linux:      "ca9647932b1c54463e705e3c56ea0836456252dcb9dda44f55e4f38e934080ab"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "openssl@4"

  # Upstream does not currently accept external contributions.
  # Remove `pass-uniffi-bindgen` crate
  patch :DATA

  allow_network_access! :test

  def fetch
    # Regenerate `Cargo.lock` after removing `pass-uniffi-bindgen` member
    system "cargo", "generate-lockfile"
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "pass-cli")
    generate_completions_from_executable(bin/"pass-cli", "completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pass-cli --version")
    assert_match "Successful", shell_output("#{bin}/pass-cli logout --force")

    # Most operations require an authenticated session or keyring access.
    ENV["PROTON_PASS_KEY_PROVIDER"] = "fs"
    output_log = testpath/"output.log"
    pid = spawn bin/"pass-cli", "login", [:out, :err] => output_log.to_s
    sleep 5
    assert_match "Waiting for authentication to complete", output_log.read
  ensure
    if pid
      Process.kill "TERM", pid
      Process.wait pid
    end
  end
end

__END__
diff --git a/Cargo.toml b/Cargo.toml
index 8be08b9..380a618 100644
--- a/Cargo.toml
+++ b/Cargo.toml
@@ -8,8 +8,6 @@ default-members = [
     "pass-fs",
     "pass",
     "pass-derive",
-    # maturin runs its `uniffi-bindgen` bin (in the default members) to generate the Python bindings
-    "pass-uniffi-bindgen"
 ]
 resolver = "2"
 
