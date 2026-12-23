class Supabase < Formula
  desc "Postgres development platform"
  homepage "https://supabase.com/docs/reference/cli/about"
  url "https://github.com/supabase/cli/archive/refs/tags/v3.8.0.tar.gz"
  sha256 "4bd7d738dc8e23a5bfd470c2ee79083b1c78c1323de1414b1f3f4feb3c4568cb"
  license "MIT"
  head "https://github.com/supabase/cli.git", branch: "develop"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "19dd71c85ad1e0322fbffa272f084881192141bff36500c9e9306fa614f0841a"
    sha256 arm64_golden_gate: "958ea2c69cb613a0f173d545a0dd0a934af29331dcbc54cf392bab8a90ed75d4"
    sha256 arm64_tahoe:       "20ffbd5717982d5efbefc090c16d0b44fdb0b12f90ed0af166ad810bec2ed19a"
    sha256 arm64_sequoia:     "056836db6cff200ad81b1f19289a0e7f06b34c2003a6cbbb58399ea134fc1311"
    sha256 arm64_linux:       "dc703b6fd20b7759f4c47524281990420b889c5fc42b2d563649ad6b2c997fc5"
    sha256 x86_64_linux:      "385775c1cc917daa1003de5f0c9fa0a922a5025f3b7deb76b1f4b586c4380f6b"
  end

  depends_on "bun" => :build
  depends_on "node" => :build
  depends_on "pnpm" => :build

  on_linux do
    depends_on "icu4c@79"
  end

  deny_network_access!

  def fetch
    system "pnpm", "install", "--frozen-lockfile", "--ignore-scripts"
  end

  def install
    # The tag archive carries a placeholder version; upstream inject the real one at release.
    system "bun", "apps/cli/scripts/sync-versions.ts", "--version", version.to_s

    cd "apps/cli" do
      system "bun", "scripts/build-binary.ts"
      bin.install "dist/supabase"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/supabase --version")

    system bin/"supabase", "init", "--yes"
    assert_path_exists testpath/"supabase/config.jsonc"
    assert_match "failed to inspect container health", shell_output("#{bin}/supabase status 2>&1", 1)
    assert_match "Access token not provided", shell_output("#{bin}/supabase projects list 2>&1", 1)
  end
end
