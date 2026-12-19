class EncoreNightly < Formula
  desc "Encore v2 CLI for building backend applications"
  homepage "https://encore.dev"
  license "MPL-2.0"

  # Keep the bundled libraries' @rpath IDs.  Everything in the archive loads
  # them by relative paths, and some (ICU's) have no header room for the
  # absolute IDs Homebrew would write instead.
  preserve_rpath

  release_version = "2.1.0-nightly.20261219"
  checksums = {
    "aarch64-apple-darwin" => "aafff3d230afb4c969bac074556b3fc14ffa281deb14a2ee4a35a2c5c87b665d",
    "x86_64-apple-darwin" => "cb1bf56ec7ab98620d04cb80a23234e2b7ea50060d3ea16ebde6868d7a4c06e0",
    "aarch64-unknown-linux-gnu" => "afab78f99afc5b89e0f08c3dce0ac343e780409dfbc6860dbd51db4a3d3acfe6",
    "x86_64-unknown-linux-gnu" => "e56dad13944a1d932f1309b084be207986f24cc4801a61e9d3f7ac46fb352630",
  }

  arch = "aarch64"
  platform = "apple-darwin"
  on_intel do
    arch = "x86_64"
  end
  on_linux do
    platform = "unknown-linux-gnu"
  end
  target = "#{arch}-#{platform}"

  url "https://d2f391esomvqpi.cloudfront.net/v2/v#{release_version}/encore-#{target}.tar.gz"
  version release_version
  sha256 checksums.fetch(target)

  def install
    libexec.install Dir["*"]
    bin.install_symlink libexec/"bin/encore" => "encore-nightly"
    executable = bin/"encore-nightly"
    if quiet_system executable, "completion", "bash"
      generate_completions_from_executable(executable, "completion")
    end

    # `git push` to an encore:// remote runs git-remote-encore, which git
    # finds on PATH by that exact name, so only one formula can link it.
    # Another Encore formula's (v1's, or another channel's) pushes the same
    # way, so it is left in place; this formula's own, from the version being
    # upgraded, is replaced.
    linked = HOMEBREW_PREFIX/"bin/git-remote-encore"
    other_formula = linked.exist? && !linked.realpath.to_s.start_with?("#{HOMEBREW_CELLAR}/#{name}/")
    bin.install_symlink libexec/"bin/git-remote-encore" unless other_formula
  end

  def caveats
    <<~EOS
      Encore downloads its optional parts, such as the Postgres local databases
      run on and each language's runtime, when an app first needs them, and
      keeps them apart from this formula. To fetch what an app needs now, run
      in the app:
        encore-nightly component add
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/encore-nightly --version")
  end
end
