class Skip < Formula
  desc "Tool for building Swift apps for Android"
  homepage "https://skip.dev"
  url "https://github.com/skiptools/skip/archive/refs/tags/1.9.26.tar.gz"
  sha256 "401cdabd2c1b5de63743609c2b106623ea71c06d6eea9a8316781e2f2d4f7bb0"
  license "Apache-2.0" => { with: "Swift-exception" }
  head "https://github.com/skiptools/skip.git", branch: "main"

  bottle do
    manifest_sha256 "30b951b6a58dd83711f9bba42bfbe47b0d990fb685ba770f192336f6dc766082"
    sha256 arm64_golden_gate: "10fcd57ac51d0eed5e9a8b3a7715b864c009304c1b17584147cf5674a21e5171"
    sha256 arm64_tahoe:       "59c3cd76fccfd890ad0b547f3a117e6810f9722849d94d267866a41b73581b42"
    sha256 arm64_sequoia:     "5a3428a5b631b8ec0557d9df947e7a2e75732949869ade493cfaa0979c29a041"
    sha256 arm64_linux:       "ebc71328829d1eee6ad4c1b6835134c4346ced594f137a9403373b2beaa556de"
    sha256 x86_64_linux:      "7df6e56fb29c72cf3c138abf17bd7a8e154908f60b84e407a616320bfe38b026"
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
