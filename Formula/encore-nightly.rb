class EncoreNightly < Formula
  desc "Encore v2 CLI for building backend applications"
  homepage "https://encore.dev"
  license "MPL-2.0"

  # Keep the bundled libraries' @rpath IDs.  Everything in the archive loads
  # them by relative paths, and some (ICU's) have no header room for the
  # absolute IDs Homebrew would write instead.
  preserve_rpath

  release_version = "2.1.0-nightly.20261223"
  checksums = {
    "aarch64-apple-darwin" => "02dcace23073713481f4bd987abcc8c62e1c6373d6b30ad88596084b865fc25f",
    "x86_64-apple-darwin" => "ecce5454699b876d39132553f453418bc2d1bad07a1b6eaf427126fc4ad27e0c",
    "aarch64-unknown-linux-gnu" => "c464a9c7159a23ef75fb3f53b43965831ab43c5a3ef006f6b1e457a0f6f13d96",
    "x86_64-unknown-linux-gnu" => "fcd33fa4bafa8bd1bf2a3eecbbae4e520fc4dddf183e657e2d4aa0cf4fee1c96",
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
