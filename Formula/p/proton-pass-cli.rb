class ProtonPassCli < Formula
  desc "Command-line interface for Proton Pass"
  homepage "https://protonpass.github.io/pass-cli/"
  url "https://github.com/protonpass/pass-cli/archive/refs/tags/2.8.2.tar.gz"
  sha256 "7712b670c36090381fd67175cf87cb4eec8cfe39fc07a8ecd87bb026bc26bb0a"
  license "GPL-3.0-or-later"

  bottle do
    manifest_sha256 "a5bba94207ec48282a4dda055fe0ba5867f9f96b2998d88fd697489b6460f94d"
    sha256 cellar: :any, arm64_golden_gate: "b099afd82109b855322e1638ca9e843e8c7fb21376da2be296a91020a07385b6"
    sha256 cellar: :any, arm64_tahoe:       "6d59a8fa4099f2fba0fdc3986aa927d70fdb49b9c3b9a41c103db4bfcf7727f2"
    sha256 cellar: :any, arm64_sequoia:     "c51c0b9c0643d039f01005f65f380edcff89d419338c27e3b544089f9a813f82"
    sha256 cellar: :any, arm64_linux:       "8244fe9a9ec0a759100e5c2cb1e11e96fea9deb165abf7e38a52caf399d2d990"
    sha256 cellar: :any, x86_64_linux:      "e6e4f1f0d0474bcb9e8a0adad2d9d7f9b498dab84df80f4b1e3bc36f9a5ec367"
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
    with_test_process(bin/"pass-cli", "login", [:out, :err] => output_log.to_s) do
      sleep 5
      assert_match "Waiting for authentication to complete", output_log.read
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
 
