//
//  ServiceApi.swift
//  Zenlife
//
//  Created by SAIL on 04/09/25.
//


import Foundation

struct ServiceApi {
    //base url
    static var baseURL = "http://14.139.187.229:8081/zenlife/"
    //user
    static var Userlogin = baseURL + "userlogin.php"
    static var userregister = baseURL + "userregister.php"
    static var userresetpassword = baseURL + "userresetpassword.php"
    static var usernameedit = baseURL + "usernameedit.php"
    static var uploadprofileimage = baseURL + "uploadprofileimage.php"
    static var deleteaccount = baseURL + "deleteaccount.php"
    
    //admin
    static var adminsignin = baseURL + "adminsignin.php"
    
    //upload
    static var upload = baseURL + "upload.php"
    
    //common
    static var savemood = baseURL + "savemood.php"
    static var privacy = baseURL + "privacy.php"
    static var recently_played = baseURL + "recently_played.php"
    static var survey = baseURL + "survey.php"
    static var update_progress = baseURL + "update_progress.php"
    static var setcurrentsong = baseURL + "setcurrentsong.php"
    
    static var Getlikedsong = baseURL + "getlikedsongs.php"
    
    static var Getplaylist = baseURL + "getplaylist.php"
    
    static var Getprogress = baseURL + "get_progress.php"
    
    static var Getsong = baseURL + "getsong.php"
    
    
    
    
}

