class Cmigemo < Formula
  desc "Migemo is a tool that supports Japanese incremental search with Romaji"
  homepage "https://www.kaoriya.net/software/cmigemo"
  url "https://github.com/koron/cmigemo/archive/refs/tags/v1.8.0.tar.gz"
  sha256 "5b7c1661c7453844b4f1a316d1441477b3c898dae1feaf8db95fba4ca2d02e8e"
  license all_of: [
    "MIT",
    "GPL-2.0-or-later", # SKK-JISYO.L
  ]
  version_scheme 1

  bottle do
    manifest_sha256 "39a59f736166a379fbcbcb5492b990690cbf54c97cfd77c4ae34daada1133f74"
    sha256 arm64_golden_gate: "047792f30bd975d5d307e19efae9283f34dccca17bb4df35855a4b6ab3bee506"
    sha256 arm64_tahoe:       "6712e53f97f4dc6171a0b1571116f707d8dc3ba6052531066527dab4a1c2c6a6"
    sha256 arm64_sequoia:     "4b2e8a8e4b7afab0e20f9624e8271a93dbb01fa36b16f2271a50568763f914ac"
    sha256 arm64_linux:       "1238aa5126124529e02d80588aaf19aeaab1b2c7192f687fd9f3166e3806402f"
    sha256 x86_64_linux:      "43e7aac495587ab3cba8adff007e6a641dd9bfb6a29175465a1b8d2e57eb0741"
  end

  head do
    url "https://github.com/koron/cmigemo.git", branch: "main"
    depends_on "zstd"
  end

  depends_on "cmake" => :build

  uses_from_macos "perl" => :build

  # Build script downloads https://skk-dev.github.io/dict/SKK-JISYO.L.gz but it
  # is unversioned so using the file from corresponding GitHub repository
  resource "SKK-JISYO.L" do
    url "https://raw.githubusercontent.com/skk-dev/dict/92805b63e10b16fc3724d8ec5e0e0977a91dc136/SKK-JISYO.L.gz"
    version "92805b63e10b16fc3724d8ec5e0e0977a91dc136"
    sha256 "4236e1ae2ba667520922fc5aa406f77d8e30f3590421d34f41f46af641bb48aa"

    livecheck do
      url "https://api.github.com/repos/skk-dev/dict/branches/gh-pages"
      strategy :json do |json|
        json.dig("commit", "sha")
      end
    end
  end

  deny_network_access!

  def install
    (buildpath/"build/dict").install resource("SKK-JISYO.L")

    system "cmake", "-S", ".", "-B", "build", "-DCMAKE_INSTALL_RPATH=#{rpath}", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  def caveats
    <<~EOS
      See also https://github.com/emacs-jp/migemo to use cmigemo with Emacs.
      You will have to save as migemo.el and put it in your load-path.
    EOS
  end

  test do
    output = pipe_output("#{bin}/cmigemo -q -d #{pkgshare}/utf-8/migemo-dict", "kaki\n", 0)
    assert_match "かき", output
    assert_match "カキ", output
  end
end
