class Supabase < Formula
  desc "Postgres development platform"
  homepage "https://supabase.com/docs/reference/cli/about"
  url "https://github.com/supabase/cli/archive/refs/tags/v3.7.0.tar.gz"
  sha256 "55daaf7a77a0b325d102528996b5f41ea3aa32387eaad0caeda26662987b6061"
  license "MIT"
  head "https://github.com/supabase/cli.git", branch: "develop"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "874faccea0653b7bce6ebee8f8235eb521b8ad440e55a58abebcbfd12760b03b"
    sha256 arm64_golden_gate: "8dd41497ded5cd48e34a297d2d7a2bdc3756e73afe1ac7380502eebb9a2716dc"
    sha256 arm64_tahoe:       "beefa91130642823c27f9f675ec577126273887340f4a8b545bef51d98a1e426"
    sha256 arm64_sequoia:     "990195e7b7ae3f0d29e0caf77275ff25b4b23f98288e1d3151ebf5b956b93b65"
    sha256 arm64_linux:       "879912e25c198ec8361d22ffd481419df1e09efc3bc73bdb3a5aea790d1ebb10"
    sha256 x86_64_linux:      "ad8ba575418fb5f0581d7ea904cacc90e5207a17c38928a7904c41ef4ef478ab"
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
