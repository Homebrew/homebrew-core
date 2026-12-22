class Ascelerate < Formula
  desc "Command-line tool for the App Store Connect API"
  homepage "https://ascelerate.dev"
  url "https://github.com/keremerkan/ascelerate/archive/refs/tags/v0.39.0.tar.gz"
  sha256 "c0ce2afa5491a82f9e838aa3978bf55a12d5c5c1c61508a6f9428325763f6f0c"
  license "MIT"
  head "https://github.com/keremerkan/ascelerate.git", branch: "main"

  bottle do
    manifest_sha256 "78f45ee5f03b1b1c527f8790f344b67c54e53950b32d249f4b453e627b9267e1"
    sha256 arm64_golden_gate: "79233c2de5be480c54ca97d5d3f3757d05efd1435d6b4c75a46197d80d274740"
    sha256 arm64_tahoe:       "0625ccf512127f9c8a92d2d0a0022421bd9c041a17541b1c331198034b165c28"
    sha256 arm64_sequoia:     "76fd42c9af933633752c97958f56be3f5d8da401fd8de4e4c7470d592d42ef82"
  end

  depends_on xcode: ["26.0", :build]
  depends_on macos: :sequoia

  deny_network_access!

  def fetch
    # SwiftPM tries to apply its own sandbox, which cannot nest inside the
    # build sandbox; Homebrew's sandbox still confines the whole process.
    system "swift", "package", "resolve", "--disable-sandbox"
  end

  def install
    # The generated App Store Connect client is one large module: optimizing it takes about 17 GB
    # of compiler memory, without optimization about 9 GB. The commands spend their time on the
    # network, so the unoptimized build runs as fast.
    system "swift", "build", *std_swift_args, "--product", "ascelerate", "-Xswiftc", "-Onone"
    bin.install ".build/release/ascelerate"
    generate_completions_from_executable(bin/"ascelerate", "--generate-completion-script")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ascelerate version")
    assert_match "No configuration found", shell_output("#{bin}/ascelerate apps list 2>&1", 1)

    system bin/"ascelerate", "screenshot", "create-helper", "-o", testpath/"ScreenshotHelper.swift", "-y"
    assert_match "ScreenshotHelperVersion", (testpath/"ScreenshotHelper.swift").read
  end
end
