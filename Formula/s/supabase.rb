class Supabase < Formula
  desc "Postgres development platform"
  homepage "https://supabase.com/docs/reference/cli/about"
  url "https://github.com/supabase/cli/archive/refs/tags/v3.5.0.tar.gz"
  sha256 "2f27248e6ba2a86e403523554a3121659a1661a704b3d3d0e912d8bbc69d628c"
  license "MIT"
  head "https://github.com/supabase/cli.git", branch: "develop"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "cbb733d1ddbf5f376c5e8e602312087edd50a541a62b97426c712435af845ae2"
    sha256 arm64_golden_gate: "6bac176e995a975361a3adb541f936cfd86941650408bef123fe5fd8486aba0e"
    sha256 arm64_tahoe:       "2964b93869920e10d1497d57e8c6aa5be9abf341b74e0c22b03ceb6aee74d8fe"
    sha256 arm64_sequoia:     "e7a91683a003c70439e5db25178690d85df6b6791ae44dc61921e82f4a751797"
    sha256 arm64_linux:       "eca6816dcc3ffc7ec502ee23ede4894a8d863eb15dd7801bcf11fab09b7437e9"
    sha256 x86_64_linux:      "9d8e6d4fbd09d926d32436c3af31a9030a07512b00b642c530beb5aae9021360"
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
