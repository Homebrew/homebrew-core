class Naturaldocs < Formula
  desc "Extensible, multi-language documentation generator"
  homepage "https://www.naturaldocs.org/"
  license "AGPL-3.0-only"

  stable do
    version "2.4"

    on_macos do
      on_arm do
        url "https://www.naturaldocs.org/download/natural_docs/2.4/naturaldocs-2.4-macos-arm64.tar.gz"
        sha256 "822711c1777c2c534d4b30f8aae9014adfa4b81206435a6c889f885f0d33b043"
      end

      on_intel do
        url "https://www.naturaldocs.org/download/natural_docs/2.4/naturaldocs-2.4-macos-x64.tar.gz"
        sha256 "4b5cc10cbc024bc6fd3ca8d12265ec6e4efbbe0930b9e78685540f82994fc6e9"
      end
    end

    on_linux do
      on_arm do
        url "https://www.naturaldocs.org/download/natural_docs/2.4/naturaldocs-2.4-linux-arm64.tar.gz"
        sha256 "1d847068bdffea5822a83bf0e07bc2f9957107815f8c57c40e4a9d9658a2b48b"
      end

      on_intel do
        url "https://www.naturaldocs.org/download/natural_docs/2.4/naturaldocs-2.4-linux-x64.tar.gz"
        sha256 "7da00abc6f79b238f4d68388c2280604d0556b08045d213270a5fac9f4a9b6a1"
      end
    end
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
    depends_on "dotnet@10"
  end

  preserve_rpath
  deny_network_access!

  def platform
    os = nil
    arch = nil

    on_macos { os = "macOS" }
    on_linux { os = "Linux" }
    on_arm   { arch = "ARM64" }
    on_intel { arch = "x64" }

    "#{os}_#{arch}"
  end

  def fetch
    return unless build.head?

    system "dotnet", "restore", "CLI/CLI.csproj",
      "-p:Configuration=Release",
      "-p:Platform=#{platform}",
      "-p:PublishProfile=#{platform}"
  end

  def install
    if build.head?
      args = %W[
        --output #{libexec}
        --no-restore
        -p:Configuration=Release
        -p:Platform=#{platform}
        -p:PublishProfile=#{platform}
      ]

      system "dotnet", "publish", "CLI/CLI.csproj", *args
    else
      libexec.install Dir["*"]
    end

    bin.install_symlink libexec/"naturaldocs"
  end

  test do
    unless build.head?
      assert_match version.to_s, shell_output("#{bin}/naturaldocs -v")
    end

    output = shell_output("#{bin}/naturaldocs --list-encodings")
    assert_match "Unicode (UTF-8)", output
  end
end
