class Lume < Formula
  desc "Create and manage Apple Silicon-native virtual machines"
  homepage "https://cua.ai"
  url "https://github.com/trycua/cua/archive/refs/tags/lume-v0.11.24.tar.gz"
  sha256 "bc9f5b00c1e3b3aaac0ebbfe4aa12e34b606f14fba3d7dd82bde0a96304d45bc"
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
    manifest_sha256 "f3c26788ec1f1e3908dfe250cee5037234daf3c10a9767dd9c4e418acbd22b0e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3f6b8a5871a8a2a771454cfe4c286d3327b639ab583fb3a826e650c532ec4eda"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "75b319afcc0f724edd2b3e50120193e32df5bc70016580e00b6dc21dbf9ccd51"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f91c3bd16cbdc2db64e9465cceaee779bda1262d23833c9cfbbd7867a0a8afa0"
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
      system "swift", "build", "--product", "lume", *std_swift_args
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
    ENV["LUME_HOME"] = testpath # for `server.token`
    port = free_port
    with_test_process(bin/"lume", "serve", "--port", port.to_s) do
      sleep 5
      token = (testpath/"server.token").read.chomp
      # Serves 404 Not found if no machines created
      assert_match %r{^HTTP/\d(.\d)? (200|404)},
                   shell_output("curl -si -H 'Authorization: Bearer #{token}' localhost:#{port}/lume").lines.first
    end
  end
end
