Extension { #name : 'LeContent' }

{ #category : '*Gt4Grug' }
LeContent >> withAllChildrenAndDepthsDepthFirstDo: aBlock [
	"NB: To get all nodes in the correct order, the parent node must be handled before the children."

	self withAllChildrenAndDepthsDepthFirstDo: aBlock at: 0
]

{ #category : '*Gt4Grug' }
LeContent >> withAllChildrenAndDepthsDepthFirstDo: aBlock at: aLevel [
	"NB: To get all nodes in the correct order, the parent node must be handled before the children."

	aBlock value: self value: aLevel.
	self
		childrenDo: [ :each | each withAllChildrenAndDepthsDepthFirstDo: aBlock at: aLevel + 1 ]
]
