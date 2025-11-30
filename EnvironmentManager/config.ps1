return @{
    'profiles' = @{
        'my-android-project' = @{
            '@programs'    = @('nodejs:20', 'jdk:17')
            'ANDROID_HOME' = "$env:LOCALAPPDATA\Android\SDK"
            'JAVA_HOME'    = { "$env:PROGRAM_ROOT_TEMURIN" }
        }
    }
}
