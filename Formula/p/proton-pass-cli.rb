class ProtonPassCli < Formula
  desc "Command-line interface for Proton Pass"
  homepage "https://protonpass.github.io/pass-cli/"
  url "https://github.com/protonpass/pass-cli/archive/refs/tags/2.8.0.tar.gz"
  sha256 "ca42434c2fb6825083e3952a0f90d2063a645ae6c25fbb5654b74a404e299d87"
  license "GPL-3.0-or-later"

  bottle do
    manifest_sha256 "9840996d8267bf852f5c53b3f6cf2ba7dc737f8dbeb0824289b236f15ea15203"
    sha256 cellar: :any, arm64_golden_gate: "f440f9b15128280ec21726639ce837c3ab56484b5c9d9376717bc3f6db5b315a"
    sha256 cellar: :any, arm64_tahoe:       "1c3a88d1e6fab7c1596ce822bc8e924e5cf22cd287fd492bb60bcd92ac58a5b0"
    sha256 cellar: :any, arm64_sequoia:     "2f5a9f1b8676698453229543fc72822406c20f04413da1de3c17fd14dab0daaf"
    sha256 cellar: :any, arm64_linux:       "00d3f5ea3e43da047dd887d8ca973ae39f9635e0b256cd86e437f67eb07ad37f"
    sha256 cellar: :any, x86_64_linux:      "a7bd44d11b257beb4f248a320b759b66f4ed73b5177ecb8619a4ef54b10cdd29"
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
 
