class Skip < Formula
  desc "Tool for building Swift apps for Android"
  homepage "https://skip.dev"
  url "https://github.com/skiptools/skip/archive/refs/tags/1.9.27.tar.gz"
  sha256 "5ce4d6d9fb58dff70f5e320bab283ae4af83d33da4ba36602943544481c298ac"
  license "Apache-2.0" => { with: "Swift-exception" }
  head "https://github.com/skiptools/skip.git", branch: "main"

  bottle do
    manifest_sha256 "fefbe85bafac999a04a28bc39eebb5996ba368d0629ff0f2683f14c0341475ca"
    sha256 arm64_golden_gate: "b25b1630ade40af36dc6eb9351cb6f8592935e35becb22f959e40cd3f9c2a747"
    sha256 arm64_tahoe:       "f8f077e4640b1d4949df6d7c2f32287114a0d0b18651718b5453aa7b087cf2a6"
    sha256 arm64_sequoia:     "66137a6f22b0fe5a46f536778c87660902839f22829250638ea294bd1c8feaca"
    sha256 arm64_linux:       "3079e1a6dd5ba0c25a5c6481b40d970a926be432ae73725ffe72914add47d5cc"
    sha256 x86_64_linux:      "497ae07a47e0279412d65467f65d008f69b18a0b945b1d89ed26554f722af6fb"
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
