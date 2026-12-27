class Skip < Formula
  desc "Tool for building Swift apps for Android"
  homepage "https://skip.dev"
  url "https://github.com/skiptools/skip/archive/refs/tags/1.9.29.tar.gz"
  sha256 "5d7d2e2550cce1e35525b9d0c2189fb318d1e7db4a4f167735ccb963bbc78d24"
  license "Apache-2.0" => { with: "Swift-exception" }
  head "https://github.com/skiptools/skip.git", branch: "main"

  bottle do
    manifest_sha256 "b3663678ea2b28c4b415af9ccf8e092881f35aa59bb4ee3617151e16cc27269e"
    sha256 arm64_golden_gate: "4c13e34b0068896b3544ca3edbe2d729d27b7cfa1e93d7ba0d7f452b14303ffc"
    sha256 arm64_tahoe:       "98dd16c8e84321797e4450902a53b3c370171361ed68a07545f6a2aa596f537e"
    sha256 arm64_sequoia:     "3cf770ca3d5f563e73ca5e32c0b5a5008dd0b3b80e7c9c0a283319dbcad000a2"
    sha256 arm64_linux:       "3dc067d262f1f4b60cd0ec11ced40b97b01372f1221af9f0eaa7cea075a71c7f"
    sha256 x86_64_linux:      "f8634ab2d8f9d2c1afa2d43356c790ed7e38637e5332a9c1d0c9851834a1e4eb"
  end

  depends_on "gradle"
  depends_on "openjdk"
  depends_on "swiftly"

  uses_from_macos "swift" => [:build, :test]
  uses_from_macos "curl"
  uses_from_macos "libxml2"

  on_macos do
    depends_on xcode: :build
  end

  on_linux do
    depends_on "libarchive"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    # SwiftPM tries to apply its own sandbox, which cannot nest inside the
    # build sandbox; Homebrew's sandbox still confines the whole process.
    system "swift", "package", "--package-path", "skipstone", "resolve", "--disable-sandbox"
  end

  def install
    # Swift Build bypasses our compiler and linker shims, so use the native build system.
    args = %w[--build-system native]
    args += %w[--static-swift-stdlib -Xswiftc -use-ld=ld] if OS.linux?

    system "swift", "build", "--package-path", "skipstone", "--product", "SkipRunner", *args, *std_swift_args
    bin.install "skipstone/.build/release/SkipRunner" => "skip"
    generate_completions_from_executable(bin/"skip", "--generate-completion-script")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/skip version")
    system bin/"skip", "welcome"
    system bin/"skip", "init", "--no-build", "--transpiled-app", "--appid", "some.app.id", "some-app", "SomeApp"
    assert_path_exists testpath/"some-app/Package.swift"
  end
end
