extends Node

#Make sure to have the vars that need to reset in the fuction
var InsideMenu = false
var GameOver = false
var TextboxOpen = false

#resets all global variables
func reset_all():
	InsideMenu = false
	GameOver = false
	TextboxOpen = false


# vars used in the plinko minigame
var Score = 0
var CurrentBall = null
