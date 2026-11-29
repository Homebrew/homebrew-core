class Baguette < Formula
  desc "Headless iOS Simulator manager and host-side input injection for iOS 26"
  homepage "https://tddworks.github.io/baguette/"
  url "https://github.com/tddworks/baguette/archive/refs/tags/v0.5.3.tar.gz"
  sha256 "cc102ba1e4edc5be0b85aad37c1513b838e9d6b23d3d4db9440a1944b9c8067f"
  license "Apache-2.0"
  head "https://github.com/tddworks/baguette.git", branch: "main"

  bottle do
    manifest_sha256 "663172b2d26cb38958e9ebdbd77b583e9c9d6ae99a02f7901c705b71afdca29d"
    sha256 cellar: :any, arm64_golden_gate: "8fcc3cd096e7612371bd597d53429b0c83ca5f7158bd0f257fa57979e8a6e6da"
    sha256 cellar: :any, arm64_tahoe:       "41a1d538a9455cdfabf34068302a9d4c5ba6f359ec1b1b55f0ec3ad8b67fb4a2"
  end

  depends_on xcode: ["26.0", :build]
  depends_on arch: :arm64
  depends_on macos: :tahoe

  # `swift build` fetches packages
  deny_network_access!

  def fetch
    # SwiftPM tries to apply its own sandbox, which cannot nest inside the
    # build sandbox; Homebrew's sandbox still confines the whole process.
    system "swift", "package", "resolve", "--disable-sandbox"
  end

  def install
    # replace version like upstreams release process
    inreplace "Sources/Commands/Version.swift",
              'let baguetteVersion = "0.1.61"',
              "let baguetteVersion = \"#{version}\""

    # Rebuild the iOS-Simulator injection dylibs from source: upstream ships them prebuilt and universal,
    # which `brew audit` rejects. Mirrors each Injected/*/build.sh, for this arch only.
    # `-target *-simulator` stamps the iOS-Simulator platform load command, and `-headerpad_max_install_names`
    # leaves room for the Cellar-path ID Homebrew writes during relocation. Homebrew re-signing over
    # `-adhoc_codesign` is fine: baguette copies the dylib to a content-hashed path before injecting it.
    arch = Hardware::CPU.arch.to_s
    sdk = Utils.safe_popen_read("xcrun", "--sdk", "iphonesimulator", "--show-sdk-path").chomp
    dylibs = {
      "VirtualCamera"  => %w[Foundation UIKit QuartzCore CoreGraphics AVFoundation CoreMedia CoreVideo
                             ImageIO CoreServices],
      "VirtualMotion"  => %w[Foundation CoreMotion],
      "VirtualNetwork" => %w[Foundation],
    }
    dylibs.each do |name, frameworks|
      dylib = "Sources/Baguette/Resources/#{name}/#{name}.dylib"
      rm dylib

      clang_args = %W[
        -arch #{arch} -isysroot #{sdk}
        -target #{arch}-apple-ios17.0-simulator
        -dynamiclib -fobjc-arc -ldl
        -I Injected/#{name}/Sources -o #{dylib}
        -install_name @rpath/#{name}.dylib
        -Wl,-headerpad_max_install_names
        -Wl,-adhoc_codesign
      ]
      clang_args += frameworks.flat_map { |framework| ["-framework", framework] }
      clang_args += Dir["Injected/#{name}/Sources/*.m"]

      system "xcrun", "clang", *clang_args
    end

    system "swift", "build", *std_swift_args

    # Binary and its SPM resource bundle must sit side-by-side at runtime —
    # WebRoot resolves the bundle via dladdr from the executable's directory.
    # Install both into libexec and symlink the binary into bin.
    libexec.install ".build/release/Baguette" => "baguette"
    libexec.install ".build/release/Baguette_Baguette.bundle"
    bin.install_symlink libexec/"baguette"

    deuniversalize_machos
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/baguette --version")

    # The top-level help lists the simulator-control subcommands, confirming
    # the binary and its argument parser initialize without a booted device.
    assert_match "Headless iOS simulator control", shell_output("#{bin}/baguette --help")

    # Unknown subcommands are rejected with a usage error (exit code 64),
    # exercising real argument parsing offline with no booted simulator.
    assert_match "Usage: baguette", shell_output("#{bin}/baguette no-such-command 2>&1", 64)
  end
end
