class Mox < Formula
  desc "Modern full-featured open source secure mail server"
  homepage "https://www.xmox.nl"
  url "https://github.com/mjl-/mox/archive/refs/tags/v0.0.18.tar.gz"
  sha256 "7ea47e9025b616cc8155de853a9de0156df1e115205d61f74c9a38c331bc82d4"
  license "MIT"
  head "https://github.com/mjl-/mox.git", branch: "main"

  bottle do
    manifest_sha256 "a07f6387d9f09bfd2283db0c4eb3e1d0681c4a7baf76c294d60dad233be8b3da"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "db57d0217086a61be0e97b5061de5a7872cc3c2945b66184a81f48587e7b8116"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "db57d0217086a61be0e97b5061de5a7872cc3c2945b66184a81f48587e7b8116"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "db57d0217086a61be0e97b5061de5a7872cc3c2945b66184a81f48587e7b8116"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c627d59e47ce8ee0eeb3fc8cd958a3d524775f57283c71086447a21c4dda273c"
    sha256 cellar: :any,                 x86_64_linux:      "41baa78cdf20c44339b29eb6efc8f19e5ce7952dea00e4bada76353fd55a9503"
  end

  depends_on "go" => :build

  # Allow setting the version during buildtime
  patch do
    url "https://raw.githubusercontent.com/NixOS/nixpkgs/1ac75001649e3822e9caffaad85d7f1db76e9482/pkgs/by-name/mo/mox/version.patch"
    sha256 "5c35e348e27a235fad80f6a8f68c89fb37d95c9152360619795f2fdd5dc7403f"
    type :unofficial
  end

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/mjl-/mox/moxvar.Version=#{version}
      -X github.com/mjl-/mox/moxvar.VersionBare=#{version}
      -X main.changelogURL=none
    ]
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    user = ENV["USER"]
    system bin/"mox", "quickstart", "-skipdial", "email@example.com", user
    assert_path_exists testpath/"config"
    assert_path_exists testpath/"config/mox.conf"

    assert_match "config OK", shell_output("#{bin}/mox config test")

    assert_match version.to_s, shell_output("#{bin}/mox version")
  end
end
