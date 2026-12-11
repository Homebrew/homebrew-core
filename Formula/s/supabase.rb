class Supabase < Formula
  desc "Postgres development platform"
  homepage "https://supabase.com/docs/reference/cli/about"
  url "https://github.com/supabase/cli/archive/refs/tags/v3.6.0.tar.gz"
  sha256 "80a4bf7bea9c15e39a110cdc4842aa14549bc863cf43cc438db0eacbe176b980"
  license "MIT"
  head "https://github.com/supabase/cli.git", branch: "develop"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "86064f29a3d56dac9167a67d3c6272963e3a68b2898db32600b6d28f6d9c6136"
    sha256 arm64_golden_gate: "18ee91f0616988ac0c0c76a6c741c9a3f5e16759f94e6712762137289f32f654"
    sha256 arm64_tahoe:       "20f910fa0d6ebbd04bb3d37b11f3fedf89ed4c7ee3efed34087b96e478552388"
    sha256 arm64_sequoia:     "0999191ba56330e330e487202d940829345d31fa8650283d7c11f383d866b580"
    sha256 arm64_linux:       "5d7254a74935d7d348f4239c15e8d1ae2549f2a468cd8bccd1618bd4e0b47634"
    sha256 x86_64_linux:      "c5ffd8833bd2ad9bd34e2ae19a67fce2c27dff791b5375ca42c0d1470ee01f0f"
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
    # plpgsql-deparser imports @libpg-query/parser without declaring it, which pnpm's
    # global virtual store cannot resolve. Link it in rather than patching
    # pnpm-workspace.yaml, which would invalidate the lockfile.
    deparser = (buildpath/"node_modules/.pnpm/node_modules/plpgsql-deparser").realpath
    parser = (buildpath/"node_modules/.pnpm/node_modules/@libpg-query/parser").realpath
    (deparser/"node_modules/@libpg-query").mkpath
    ln_sf parser, deparser/"node_modules/@libpg-query/parser"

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
