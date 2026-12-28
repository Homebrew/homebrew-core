class Lume < Formula
  desc "Create and manage Apple Silicon-native virtual machines"
  homepage "https://cua.ai"
  url "https://github.com/trycua/cua/archive/refs/tags/lume-v0.11.8.tar.gz"
  sha256 "446af9d2c29b0960f7ee79951466d57ef432a55802b5b85a30e968fea22ee04e"
  license "MIT"
  version_scheme 2
  head "https://github.com/trycua/cua.git", branch: "main"

  # Upstream has a track record of creating and deleting incorrect git tags
  # (e.g. lume-v0.19.0 and lume-v0.20.0) so we instead track the release-please
  # managed "versionAuthorityFile". An automated release commit is created like:
  # https://github.com/trycua/cua/commit/4c39ae238c804ebc5bbca50c5c24c48ab2716226
  livecheck do
    url "https://raw.githubusercontent.com/trycua/cua/refs/heads/main/libs/lume/VERSION"
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "5220ef0e9710a3ff037822385ba48d04103d28a8d79fe62d7ffaf3a164c88e37"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c1d8fd8b781129853f762570ba0c40f37ad24831d064f4ba4b5f0fa5a5e66395"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3c23ba8827529cb7f1bf9eb26ed4e5c76737eab1bb75d1e6b855794385b24e46"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bee60fb5d22a04ab4df3aae91d11d5d280ae1758b59f51b8f8424d6a8f905cea"
  end

  depends_on xcode: ["16.0", :build]
  depends_on arch: :arm64 # For Swift 6.0
  depends_on macos: :sequoia # Swift 6 actor isolation requires macOS 15 SDK

  allow_network_access! :test

  def fetch
    cd "libs/lume" do
      system "swift", "package", "resolve", "--disable-sandbox"
    end
  end

  def install
    cd "libs/lume" do
      # Swift Build bypasses our compiler and linker shims, so use the native build system.
      system "swift", "build", "--build-system", "native", "--product", "lume", *std_swift_args
      system "/usr/bin/codesign", "-f", "-s", "-",
             "--entitlements", "resources/lume.local.entitlements", # Avoid SIGKILL with ad-hoc signing.
             ".build/release/lume"
      libexec.install ".build/release/lume", ".build/release/lume_lume.bundle"
      bin.write_exec_script libexec/"lume"
    end
  end

  service do
    run [opt_bin/"lume", "serve"]
    keep_alive true
    working_dir var
    log_path var/"log/lume.log"
    error_log_path var/"log/lume.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/lume --version")

    # `setup --unattended` loads presets from `lume_lume.bundle`.
    # It should fail because the VM doesn't exist, not crash on missing resources.
    output = shell_output("#{bin}/lume setup does-not-exist --unattended tahoe 2>&1", 1)
    assert_match "Virtual machine not found", output

    assert_match "No virtual machines found", shell_output("#{bin}/lume ls")

    # Test management HTTP server
    port = free_port
    with_test_process(bin/"lume", "serve", "--port", port.to_s) do
      sleep 5
      # Serves 404 Not found if no machines created
      assert_match %r{^HTTP/\d(.\d)? (200|404)}, shell_output("curl -si localhost:#{port}/lume").lines.first
    end
  end
end
