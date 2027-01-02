class Naturaldocs < Formula
  desc "Extensible, multi-language documentation generator"
  homepage "https://www.naturaldocs.org/"
  license "AGPL-3.0-only"

  stable do
    version "2.4"
    url "https://github.com/NaturalDocs/NaturalDocs/archive/refs/tags/Version_2.4a.tar.gz"
    sha256 "ddb22c67576a7864c6f37090a71ffa66002e8b3391c0ed53974ea8f230defba3"
    depends_on "dotnet@10" => :build

    # Building with Homebrew's dotnet@10 causes OpenSSL and Brotli dependencies to get added to the final binaries.
    # They aren't actually used by Natural Docs but not including them here will cause the test block to fail.  See
    # https://github.com/orgs/Homebrew/discussions/6991 and related links.
    depends_on "brotli"
    depends_on "openssl@4"

    uses_from_macos "icu4c"
  end

  livecheck do
    url :head
    regex(/^Version_(\d+\.\d+(?:\.\d+)?)$/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "b24f70f965b5369113299917e5e404fa5e99a30b0daf33ad1e38fa68e92b89f6"
    sha256 cellar: :any_skip_relocation, all: "a439b159358c64b91076716aa62efc0f80cd08938a4a35daa35dd397817a474a"
  end

  head do
    url "https://github.com/NaturalDocs/NaturalDocs.git", branch: "main"
    depends_on "dotnet@10" => :build

    # See note on stable block
    depends_on "brotli"
    depends_on "openssl@4"

    uses_from_macos "icu4c"
  end

  preserve_rpath
  deny_network_access!

  def platform
    os = nil
    arch = nil

    on_macos { os = "macOS" }
    on_linux { os = "Linux" }
    on_arm { arch = "ARM64" }
    on_intel { arch = "x64" }

    "#{os}_#{arch}"
  end

  def fetch
    system "dotnet", "restore", "CLI/CLI.csproj",
      "-p:Configuration=Release",
      "-p:Platform=#{platform}",
      "-p:PublishProfile=#{platform}"
  end

  def install
    system "dotnet", "publish", "CLI/CLI.csproj",
      "--output", libexec,
      "--no-restore",
      "-p:Configuration=Release",
      "-p:Platform=#{platform}",
      "-p:PublishProfile=#{platform}"

    rm libexec.glob("**/*.pdb")
    rm libexec.glob("**/*.dbg")
    rm_r libexec.glob("**/*.dSYM")

    bin.install_symlink libexec/"naturaldocs"
  end

  test do
    unless build.head?
      assert_match version.to_s, shell_output("#{bin}/naturaldocs -v")
    end

    # Will fail if the executable is unable to access the SQLite library
    output = shell_output("#{bin}/naturaldocs -vs")
    assert_match(/SQLite \d+\.\d+/, output)

    # Will fail if UTF-8 doesn't show up in the list of supported encodings
    output = shell_output("#{bin}/naturaldocs --list-encodings")
    assert_match "Unicode (UTF-8)", output
  end
end
