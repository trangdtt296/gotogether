import com.android.build.gradle.AppExtension

val android = project.extensions.getByType(AppExtension::class.java)

android.apply {
    flavorDimensions("flavor")

    productFlavors {
        create("dev") {
            dimension = "flavor"
            applicationId = "vn.gotogether.app.dev"
            resValue(type = "string", name = "app_name", value = "GoTogether Dev")
        }
        create("prod") {
            dimension = "flavor"
            applicationId = "vn.gotogether.app"
            resValue(type = "string", name = "app_name", value = "GoTogether")
        }
    }

    buildFeatures.resValues = true
}