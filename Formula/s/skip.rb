class Skip < Formula
  desc "Tool for building Swift apps for Android"
  homepage "https://skip.dev"
  url "https://github.com/skiptools/skip/archive/refs/tags/1.9.25.tar.gz"
  sha256 "20c205d1b39ee0947e459515da616dcd525992909c9f8dab02ecc385ec99089b"
  license "Apache-2.0" => { with: "Swift-exception" }
  head "https://github.com/skiptools/skip.git", branch: "main"

  bottle do
    manifest_sha256 "1ca16f6ff5a00a952d1bf9c80e38ae33f7851333ee5909b64a8a0eab8a4497b2"
    sha256 arm64_golden_gate: "02e8517c52a9908319bde7e746531cab8ab4ef96cae1803151968658df34eb75"
    sha256 arm64_tahoe:       "ffd218487e0c7a337e59ae23e5afd5718d0a7140efd31277821a7e1c739d2a0d"
    sha256 arm64_sequoia:     "d99e96e6c76866b318ecef4e2a6c884253b6f9dcd0497e4c5f441ac2f959e854"
    sha256 arm64_linux:       "ba68aa7b29d44d5e7d8cc8ae259bc74907c1d2540889716966c79ffbfc9518e5"
    sha256 x86_64_linux:      "4da45c8a1b47cd3506ca115b3c745ea03c4226a664db7283c7210eab46003256"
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
    # FIXME: need to update brew as Swift 6.4.0+ doesn't use ld shim anymore
    if OS.linux?
      args = ENV["HOMEBREW_LIBRARY_PATHS"].to_s.split(":").flat_map { ["-Xlinker", "-L#{it}"] } +
             ENV["HOMEBREW_RPATH_PATHS"].to_s.split(":").flat_map { ["-Xlinker", "-rpath", "-Xlinker", it] }
    end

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
